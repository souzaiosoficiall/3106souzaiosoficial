import SwiftUI
import CoreLocation
import Combine

struct FakeCompassView: View {
    let onUnlock: () -> Void

    @StateObject private var compass = CompassManager()
    @Environment(\.scenePhase) private var scenePhase
    @State private var holdStartedAt: TimeInterval?
    @State private var holdProgress: Double = 0
    @State private var hasUnlocked = false

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    private let accent = Color(red: 0.92, green: 0.17, blue: 0.25)

    private var displayedDegrees: Int? {
        compass.heading.map { Int($0.rounded()) % 360 }
    }

    private var direction: String {
        guard let heading = compass.heading else { return "—" }
        let directions = ["K", "KD", "D", "GD", "G", "GB", "B", "KB"]
        return directions[Int((heading + 22.5) / 45.0) % directions.count]
    }

    var body: some View {
        GeometryReader { geometry in
            let dialSize = max(120, min(geometry.size.width - 28, min(geometry.size.height * 0.56, 420)))
            VStack(spacing: 18) {
                VStack(spacing: 5) {
                    Text("Souzaiosoficial External")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Orientação")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 12)

                Spacer(minLength: 0)

                OrientationCompassDial(heading: compass.heading ?? 0, accent: accent)
                    .frame(width: dialSize, height: dialSize)
                    .accessibilityHidden(true)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(displayedDegrees.map { "\($0)°" } ?? "—°")
                        .font(.system(size: 68, weight: .light, design: .default))
                        .monospacedDigit()
                    Text(direction)
                        .font(.system(size: 34, weight: .medium, design: .default))
                        .foregroundStyle(accent)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .foregroundStyle(.white)
                .accessibilityElement(children: .combine)

                Spacer(minLength: 0)

                VStack(spacing: 10) {
                    Text(compass.isAvailable ? "Mantenha 70° D por 4 segundos para continuar." : "Bússola indisponível neste dispositivo.")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.white.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    ProgressView(value: holdProgress)
                        .tint(accent)
                        .frame(maxWidth: 180)
                        .accessibilityLabel("Progresso da verificação de orientação")
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 18)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear {
            if scenePhase == .active { compass.start() }
        }
        .onDisappear {
            compass.stop()
        }
        .onChange(of: scenePhase) { phase in
            resetHold()
            if phase == .active {
                compass.start()
            } else {
                compass.stop()
            }
        }
        .onChange(of: compass.heading) { _ in
            evaluateHold()
        }
        .onReceive(timer) { _ in
            evaluateHold()
        }
    }

    private func resetHold() {
        holdStartedAt = nil
        holdProgress = 0
    }

    private func evaluateHold() {
        guard !hasUnlocked else { return }
        guard scenePhase == .active, displayedDegrees == 70 else {
            resetHold()
            return
        }

        let now = ProcessInfo.processInfo.systemUptime
        guard let started = holdStartedAt else {
            holdStartedAt = now
            holdProgress = 0
            return
        }
        holdProgress = min(1, max(0, (now - started) / 4))
        if holdProgress >= 1 {
            hasUnlocked = true
            compass.stop()
            onUnlock()
        }
    }
}

private struct OrientationCompassDial: View {
    let heading: Double
    let accent: Color

    var body: some View {
        Canvas { context, size in
            let dimension = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outer = dimension * 0.38

            func point(_ bearing: Double, _ radius: CGFloat) -> CGPoint {
                let angle = (bearing - heading - 90) * Double.pi / 180
                return CGPoint(
                    x: center.x + CGFloat(cos(angle)) * radius,
                    y: center.y + CGFloat(sin(angle)) * radius
                )
            }

            func circle(_ radius: CGFloat) -> Path {
                Path(ellipseIn: CGRect(
                    x: center.x - radius, y: center.y - radius,
                    width: radius * 2, height: radius * 2
                ))
            }

            context.stroke(circle(outer + 4), with: .color(.white.opacity(0.18)), lineWidth: 1)
            context.stroke(circle(dimension * 0.275), with: .color(.white.opacity(0.12)), lineWidth: 1)
            context.fill(circle(dimension * 0.125), with: .color(Color(white: 0.055)))
            context.stroke(circle(dimension * 0.125), with: .color(.white.opacity(0.16)), lineWidth: 1)

            for degree in stride(from: 0, to: 360, by: 2) {
                let major = degree % 30 == 0
                let medium = degree % 10 == 0
                let length: CGFloat = major ? 14 : medium ? 9 : 5
                var tick = Path()
                tick.move(to: point(Double(degree), outer - length))
                tick.addLine(to: point(Double(degree), outer))
                context.stroke(
                    tick,
                    with: .color(major ? .white : .white.opacity(medium ? 0.72 : 0.38)),
                    lineWidth: major ? 1.6 : 0.8
                )
            }

            for degree in stride(from: 0, to: 360, by: 30) {
                let label = Text(String(degree))
                    .font(.system(size: dimension * 0.036, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.82))
                context.draw(label, at: point(Double(degree), dimension * 0.447))
            }

            for (bearing, cardinal) in [(0.0, "K"), (90.0, "D"), (180.0, "G"), (270.0, "B")] {
                let label = Text(cardinal)
                    .font(.system(size: dimension * 0.058, weight: .semibold))
                    .foregroundColor(cardinal == "K" ? accent : .white)
                context.draw(label, at: point(bearing, dimension * 0.205))
            }

            let target = point(70, outer - 1)
            context.fill(
                Path(ellipseIn: CGRect(x: target.x - 3.5, y: target.y - 3.5, width: 7, height: 7)),
                with: .color(accent)
            )

            var guide = Path()
            guide.move(to: CGPoint(x: center.x, y: center.y - outer - 15))
            guide.addLine(to: CGPoint(x: center.x - 6, y: center.y - outer - 6))
            guide.addLine(to: CGPoint(x: center.x + 6, y: center.y - outer - 6))
            guide.closeSubpath()
            context.fill(guide, with: .color(accent))

            var centerMark = Path()
            centerMark.move(to: CGPoint(x: center.x - 9, y: center.y))
            centerMark.addLine(to: CGPoint(x: center.x + 9, y: center.y))
            centerMark.move(to: CGPoint(x: center.x, y: center.y - 9))
            centerMark.addLine(to: CGPoint(x: center.x, y: center.y + 9))
            context.stroke(centerMark, with: .color(.white.opacity(0.65)), lineWidth: 1)
        }
    }
}

class CompassManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var heading: Double?
    let isAvailable = CLLocationManager.headingAvailable()
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = kCLHeadingFilterNone
    }

    func start() {
        guard isAvailable else { return }
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
        heading = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let value = newHeading.magneticHeading
        guard newHeading.headingAccuracy >= 0, value.isFinite, value >= 0, value < 360 else {
            heading = nil
            return
        }
        heading = value
    }
}

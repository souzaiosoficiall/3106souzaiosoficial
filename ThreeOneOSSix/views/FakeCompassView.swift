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

    private var displayedDegrees: Int? {
        compass.heading.map { Int($0.rounded()) % 360 }
    }

    private var direction: String {
        guard let heading = compass.heading else { return "—" }
        let directions = ["K", "KD", "D", "GD", "G", "GB", "B", "KB"]
        return directions[Int((heading + 22.5) / 45.0) % directions.count]
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let scale = min(width / 591, height / 1280)

            ZStack {
                Color.black

                CompassDial(heading: compass.heading ?? 0, scale: scale)
                    .frame(width: 550 * scale, height: 550 * scale)
                    .position(x: width / 2, y: height * 0.395)

                Text(displayedDegrees.map { "\($0)° \(direction)" } ?? "—°")
                    .font(.system(size: 100 * scale, weight: .ultraLight))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .position(x: width / 2, y: height * 0.785)
            }
        }
        .ignoresSafeArea()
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

// MARK: - Interface da bússola

private struct CompassDial: View {

    let heading: Double
    let scale: CGFloat

    private var side: CGFloat {
        550 * scale
    }

    private var center: CGPoint {
        CGPoint(x: side / 2, y: side / 2)
    }

    private func point(
        angle: Double,
        radius: CGFloat
    ) -> CGPoint {

        let radians = angle * .pi / 180

        return CGPoint(
            x: center.x + CGFloat(sin(radians)) * radius * scale,
            y: center.y - CGFloat(cos(radians)) * radius * scale
        )
    }

    var body: some View {

        ZStack {

            Canvas { context, size in

                // Círculo central
                let centerRadius = 66 * scale

                let centerRect = CGRect(
                    x: center.x - centerRadius,
                    y: center.y - centerRadius,
                    width: centerRadius * 2,
                    height: centerRadius * 2
                )

                context.fill(
                    Path(ellipseIn: centerRect),
                    with: .color(.white.opacity(0.11))
                )

                // Marcações externas
                for degree in stride(
                    from: 0,
                    to: 360,
                    by: 2
                ) {

                    let angle = Double(degree) - heading
                    let major = degree % 10 == 0

                    var tick = Path()

                    tick.move(
                        to: point(
                            angle: angle,
                            radius: major ? 169 : 175
                        )
                    )

                    tick.addLine(
                        to: point(
                            angle: angle,
                            radius: 199
                        )
                    )

                    context.stroke(
                        tick,
                        with: .color(
                            .white.opacity(major ? 1 : 0.9)
                        ),
                        lineWidth: (major ? 2.0 : 1.1) * scale
                    )
                }

                // Cruz central fixa
                var cross = Path()

                cross.move(
                    to: CGPoint(
                        x: center.x - 111 * scale,
                        y: center.y
                    )
                )

                cross.addLine(
                    to: CGPoint(
                        x: center.x + 111 * scale,
                        y: center.y
                    )
                )

                cross.move(
                    to: CGPoint(
                        x: center.x,
                        y: center.y - 111 * scale
                    )
                )

                cross.addLine(
                    to: CGPoint(
                        x: center.x,
                        y: center.y + 111 * scale
                    )
                )

                context.stroke(
                    cross,
                    with: .color(.white.opacity(0.45)),
                    lineWidth: 1 * scale
                )

                // Indicador vermelho do norte
                let northAngle = -heading

                var north = Path()

                north.move(
                    to: point(
                        angle: northAngle,
                        radius: 226
                    )
                )

                north.addLine(
                    to: point(
                        angle: northAngle - 2.8,
                        radius: 208
                    )
                )

                north.addLine(
                    to: point(
                        angle: northAngle + 2.8,
                        radius: 208
                    )
                )

                north.closeSubpath()

                context.fill(
                    north,
                    with: .color(.red)
                )

                // Indicador branco superior fixo
                var indicator = Path()

                indicator.move(
                    to: point(
                        angle: 0,
                        radius: 262
                    )
                )

                indicator.addLine(
                    to: point(
                        angle: 0,
                        radius: 172
                    )
                )

                context.stroke(
                    indicator,
                    with: .color(.white),
                    lineWidth: 5 * scale
                )
            }

            // Números externos, sem rotação do texto
            ForEach(0..<12, id: \.self) { index in

                let degree = index * 30

                Text("\(degree)")
                    .font(
                        .system(
                            size: 23 * scale,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(.white)
                    .position(
                        point(
                            angle: Double(degree) - heading,
                            radius: 246
                        )
                    )
            }

            // Pontos cardeais
            ForEach(0..<4, id: \.self) { index in

                let letters = ["K", "D", "G", "B"]

                Text(letters[index])
                    .font(
                        .system(
                            size: 36 * scale,
                            weight: .regular
                        )
                    )
                    .foregroundStyle(.white)
                    .position(
                        point(
                            angle: Double(index * 90) - heading,
                            radius: 134
                        )
                    )
            }
        }
        .frame(width: side, height: side)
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
        manager.headingOrientation = .portrait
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

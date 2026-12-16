import SwiftUI
import CoreLocation

struct FakeCompassView: View {
    let onUnlock: () -> Void
    @StateObject private var compass = CompassManager()
    @State private var holdStart: Date?
    @State private var hasUnlocked = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Bússola
                ZStack {
                    // Círculo de ticks
                    CompassTicks()
                        .rotationEffect(.degrees(-compass.heading))

                    // Cruz central
                    Path { path in
                        path.move(to: CGPoint(x: 140, y: 20))
                        path.addLine(to: CGPoint(x: 140, y: 260))
                        path.move(to: CGPoint(x: 20, y: 140))
                        path.addLine(to: CGPoint(x: 260, y: 140))
                    }
                    .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                    .frame(width: 280, height: 280)

                    // Círculo central
                    Circle()
                        .fill(Color(red: 0.12, green: 0.12, blue: 0.13))
                        .frame(width: 80, height: 80)

                    // Letras K D G B
                    Text("K")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .offset(x: -50, y: 50)
                        .rotationEffect(.degrees(-compass.heading))
                    Text("D")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .offset(x: -70, y: -10)
                        .rotationEffect(.degrees(-compass.heading))
                    Text("G")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .offset(x: 50, y: -50)
                        .rotationEffect(.degrees(-compass.heading))
                    Text("B")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.white)
                        .offset(x: 60, y: 30)
                        .rotationEffect(.degrees(-compass.heading))

                    // Indicador vermelho (fixo no topo)
                    Triangle()
                        .fill(Color.red)
                        .frame(width: 10, height: 8)
                        .offset(y: -115)
                }
                .frame(width: 280, height: 280)

                Spacer()

                // Graus
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(Int(compass.heading))°")
                        .font(.system(size: 48, weight: .light, design: .rounded))
                    Text(cardinalDirection(compass.heading))
                        .font(.system(size: 28, weight: .light, design: .rounded))
                }
                .foregroundStyle(.white)
                .padding(.bottom, 80)
            }
        }
        .onChange(of: compass.heading) { newHeading in
            checkUnlock(newHeading)
        }
    }

    private func cardinalDirection(_ heading: Double) -> String {
        let dirs = ["K", "KD", "D", "GD", "G", "GB", "B", "KB"]
        let index = Int((heading + 22.5) / 45.0) % 8
        return dirs[index]
    }

    private func checkUnlock(_ heading: Double) {
        guard !hasUnlocked else { return }
        let target = 70.0
        if heading >= target - 2 && heading <= target + 2 {
            if holdStart == nil {
                holdStart = Date()
            } else if let start = holdStart, Date().timeIntervalSince(start) >= 4 {
                hasUnlocked = true
                onUnlock()
            }
        } else {
            holdStart = nil
        }
    }
}

struct CompassTicks: View {
    var body: some View {
        ZStack {
            ForEach(0..<72, id: \.self) { i in
                Rectangle()
                    .fill(Color.white.opacity(i % 6 == 0 ? 0.8 : 0.4))
                    .frame(width: i % 6 == 0 ? 2 : 1, height: i % 6 == 0 ? 12 : 6)
                    .offset(y: -120)
                    .rotationEffect(.degrees(Double(i) * 5))
            }
        }
        .frame(width: 280, height: 280)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

class CompassManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var heading: Double = 0
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = 1
        manager.startUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading.magneticHeading
    }
}

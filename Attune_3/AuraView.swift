//
//  AuraView.swift
//  Attune_3
//

import SwiftUI

struct AuraView: View {
    @ObservedObject var engine: AuraEngine
    var size: CGFloat = 220

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            engine.state.primaryColor.opacity(engine.glowOpacity * 0.4),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: size * 0.3,
                        endRadius: size * 0.7
                    )
                )
                .frame(width: size * 1.5, height: size * 1.5)
                .scaleEffect(engine.pulseScale * 1.05)
                .animation(.easeInOut(duration: 2.5), value: engine.pulseScale)

            Circle()
                .strokeBorder(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            engine.state.primaryColor.opacity(0.8),
                            engine.state.secondaryColor.opacity(0.2),
                            engine.state.primaryColor.opacity(0.6),
                            engine.state.secondaryColor.opacity(0.1),
                            engine.state.primaryColor.opacity(0.8)
                        ]),
                        center: .center
                    ),
                    lineWidth: 1.5
                )
                .frame(width: size * 1.1, height: size * 1.1)
                .scaleEffect(engine.pulseScale)
                .blur(radius: 2)
                .animation(.easeInOut(duration: 2.5), value: engine.pulseScale)

            Circle()
                .strokeBorder(
                    engine.state.primaryColor.opacity(engine.glowOpacity * 0.6),
                    lineWidth: 1
                )
                .frame(width: size * 0.88, height: size * 0.88)
                .scaleEffect(engine.pulseScale * 0.97)
                .animation(.easeInOut(duration: 2.5), value: engine.pulseScale)

            SilhouetteShape()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.85),
                            Color.white.opacity(0.5)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.38, height: size * 0.62)
                .shadow(color: engine.state.primaryColor.opacity(0.6), radius: 12)
        }
        .animation(.easeInOut(duration: 0.8), value: engine.state.primaryColor.description)
    }
}

struct SilhouetteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        let headR = w * 0.18
        path.addEllipse(in: CGRect(
            x: w * 0.5 - headR,
            y: h * 0.12 - headR,
            width: headR * 2,
            height: headR * 2.1
        ))

        path.move(to: CGPoint(x: w * 0.44, y: h * 0.28))
        path.addCurve(to: CGPoint(x: w * 0.56, y: h * 0.28),
                      control1: CGPoint(x: w * 0.42, y: h * 0.26),
                      control2: CGPoint(x: w * 0.58, y: h * 0.26))
        path.addCurve(to: CGPoint(x: w * 0.72, y: h * 0.58),
                      control1: CGPoint(x: w * 0.68, y: h * 0.32),
                      control2: CGPoint(x: w * 0.74, y: h * 0.48))
        path.addCurve(to: CGPoint(x: w * 0.5, y: h * 0.72),
                      control1: CGPoint(x: w * 0.72, y: h * 0.66),
                      control2: CGPoint(x: w * 0.64, y: h * 0.72))
        path.addCurve(to: CGPoint(x: w * 0.28, y: h * 0.58),
                      control1: CGPoint(x: w * 0.36, y: h * 0.72),
                      control2: CGPoint(x: w * 0.28, y: h * 0.66))
        path.addCurve(to: CGPoint(x: w * 0.44, y: h * 0.28),
                      control1: CGPoint(x: w * 0.26, y: h * 0.48),
                      control2: CGPoint(x: w * 0.32, y: h * 0.32))

        path.move(to: CGPoint(x: w * 0.28, y: h * 0.58))
        path.addCurve(to: CGPoint(x: w * 0.08, y: h * 0.68),
                      control1: CGPoint(x: w * 0.20, y: h * 0.60),
                      control2: CGPoint(x: w * 0.10, y: h * 0.62))
        path.addCurve(to: CGPoint(x: w * 0.28, y: h * 0.76),
                      control1: CGPoint(x: w * 0.06, y: h * 0.74),
                      control2: CGPoint(x: w * 0.18, y: h * 0.78))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.72))

        path.move(to: CGPoint(x: w * 0.72, y: h * 0.58))
        path.addCurve(to: CGPoint(x: w * 0.92, y: h * 0.68),
                      control1: CGPoint(x: w * 0.80, y: h * 0.60),
                      control2: CGPoint(x: w * 0.90, y: h * 0.62))
        path.addCurve(to: CGPoint(x: w * 0.72, y: h * 0.76),
                      control1: CGPoint(x: w * 0.94, y: h * 0.74),
                      control2: CGPoint(x: w * 0.82, y: h * 0.78))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.72))

        return path
    }
}

#Preview {
    ZStack {
        Color.black
        AuraView(engine: AuraEngine())
    }
}

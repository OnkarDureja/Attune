//
//  BreathingView.swift
//  Attune_3
//

import SwiftUI

// Renamed to avoid conflict with GuidedBreathingView's BreathPhase struct
enum SimpleBreathPhase {
    case inhale, hold, exhale, pause

    var label: String {
        switch self {
        case .inhale: return "Inhale"
        case .hold:   return "Hold"
        case .exhale: return "Exhale"
        case .pause:  return ""
        }
    }
    var duration: Double {
        switch self {
        case .inhale: return 4; case .hold: return 4
        case .exhale: return 6; case .pause: return 1
        }
    }
    var targetScale: CGFloat {
        switch self {
        case .inhale, .hold: return 1.4
        case .exhale, .pause: return 0.7
        }
    }
    var next: SimpleBreathPhase {
        switch self {
        case .inhale: return .hold; case .hold: return .exhale
        case .exhale: return .pause; case .pause: return .inhale
        }
    }
}

struct BreathingView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var phase           : SimpleBreathPhase = .inhale
    @State private var circleScale     : CGFloat           = 0.7
    @State private var innerGlow       : Double            = 0.2
    @State private var countdown       : Int               = 4
    @State private var timerTask       : Task<Void, Never>? = nil
    @State private var completedCycles : Int               = 0
    @State private var showYouStayed   : Bool              = false
    @State private var contentVisible  : Bool              = false

    @ScaledMetric(relativeTo: .title)  private var phaseFontSize    : CGFloat = 30
    @ScaledMetric(relativeTo: .title2) private var countdownFontSize: CGFloat = 22

    let auraColor = Color(red: 0.2, green: 0.5, blue: 1.0)

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.07).ignoresSafeArea()
            RadialGradient(
                colors: [auraColor.opacity(innerGlow * 0.22), Color.clear],
                center: .center, startRadius: 20, endRadius: 300
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 3.0), value: innerGlow)

            VStack(spacing: 0) {
                HStack {
                    Button(action: { timerTask?.cancel(); dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .light))
                            .foregroundColor(.white.opacity(0.42))
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)

                Spacer()

                ZStack {
                    Circle()
                        .fill(RadialGradient(
                            colors: [auraColor.opacity(innerGlow * 0.18), Color.clear],
                            center: .center, startRadius: 10, endRadius: 160
                        ))
                        .frame(width: 320, height: 320)
                        .scaleEffect(circleScale * 1.10)
                        .animation(.easeInOut(duration: phase.duration), value: circleScale)

                    Circle()
                        .strokeBorder(auraColor.opacity(innerGlow * 0.35), lineWidth: 0.8)
                        .frame(width: 220, height: 220)
                        .scaleEffect(circleScale * 1.05)
                        .animation(.easeInOut(duration: phase.duration), value: circleScale)

                    Circle()
                        .strokeBorder(
                            AngularGradient(
                                colors: [auraColor.opacity(0.85), auraColor.opacity(0.25), auraColor.opacity(0.85)],
                                center: .center
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: 192, height: 192)
                        .scaleEffect(circleScale)
                        .blur(radius: 0.5)
                        .animation(.easeInOut(duration: phase.duration), value: circleScale)

                    Circle()
                        .fill(RadialGradient(
                            colors: [auraColor.opacity(innerGlow * 0.10), Color.clear],
                            center: .center, startRadius: 0, endRadius: 96
                        ))
                        .frame(width: 192, height: 192)
                        .scaleEffect(circleScale)
                        .animation(.easeInOut(duration: phase.duration), value: circleScale)

                    Circle()
                        .fill(auraColor.opacity(0.75))
                        .frame(width: 6, height: 6)
                        .shadow(color: auraColor.opacity(0.9), radius: 6)

                    VStack(spacing: 8) {
                        if !phase.label.isEmpty {
                            Text(phase.label)
                                .font(.system(size: phaseFontSize, weight: .light))
                                .tracking(1)
                                .foregroundColor(.white.opacity(0.80))
                                .transition(.opacity)
                        }
                        if phase != .pause {
                            Text("\(countdown)")
                                .font(.system(size: countdownFontSize, weight: .ultraLight, design: .rounded))
                                .monospacedDigit()
                                .foregroundColor(auraColor.opacity(0.70))
                                .contentTransition(.numericText())
                        }
                    }
                    .animation(.easeInOut(duration: 0.4), value: phase.label)
                }

                Spacer()

                VStack(spacing: 20) {
                    if !phaseInstruction.isEmpty {
                        Text(phaseInstruction)
                            .font(.footnote)
                            .fontWeight(.light)
                            .tracking(0.2)
                            .foregroundColor(.white.opacity(0.40))
                            .animation(.easeInOut(duration: 0.5), value: phase)
                    }

                    if showYouStayed {
                        Text("You stayed.")
                            .font(.system(.title3, design: .serif))
                            .fontWeight(.light)
                            .tracking(1.5)
                            .foregroundColor(.white.opacity(0.60))
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    } else {
                        Text("Follow the circle")
                            .font(.caption)
                            .fontWeight(.light)
                            .tracking(1)
                            .foregroundColor(.white.opacity(0.38))
                    }
                }
                .padding(.bottom, 56)
                .opacity(contentVisible ? 1 : 0)
            }
        }
        .navigationBarHidden(true)
        .dynamicTypeSize(.xSmall ... .accessibility2)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { contentVisible = true }
            runPhase(.inhale)
        }
        .onDisappear { timerTask?.cancel() }
    }

    var phaseInstruction: String {
        switch phase {
        case .inhale: return "Breathe in slowly through your nose"
        case .hold:   return "Hold gently"
        case .exhale: return "Release slowly through your mouth"
        case .pause:  return ""
        }
    }

    func runPhase(_ p: SimpleBreathPhase) {
        phase     = p
        countdown = Int(p.duration)

        if p != .pause {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }

        withAnimation(.easeInOut(duration: p.duration)) {
            circleScale = p.targetScale
            innerGlow   = p.targetScale > 1.0 ? 0.85 : 0.30
        }

        timerTask = Task {
            var seconds = Int(p.duration)
            while seconds > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { return }
                seconds -= 1
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.3)) { countdown = seconds }
                }
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                if p == .pause {
                    completedCycles += 1
                    if completedCycles >= 3 && !showYouStayed {
                        withAnimation(.easeIn(duration: 1.2)) { showYouStayed = true }
                    }
                }
                runPhase(p.next)
            }
        }
    }
}

#Preview { BreathingView() }

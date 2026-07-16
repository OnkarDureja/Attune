//
//  GuidedBreathingView.swift
//  Attune_3
//

import SwiftUI
import AVFoundation

// MARK: - Data Model

enum BreathPhaseType {
    case inhale, hold, exhale
}

struct BreathPhase {
    let type   : BreathPhaseType
    let label  : String
    let seconds: Int
}

struct BreathSession: Identifiable {
    let id          = UUID()
    let name        : String
    let tagline     : String
    let science     : String
    let accent      : Color
    let phases      : [BreathPhase]
    let visualStyle : BreathVisualStyle

    var totalCycleDuration: Int { phases.reduce(0) { $0 + $1.seconds } }
}

// MARK: - Visual Style per Technique

enum BreathVisualStyle {
    case ripple        // 4·4·6  — expanding concentric rings
    case box           // Box    — square morphing geometry
    case sigh          // Sigh   — vertical lung gauge fills then drains
    case deepCalm      // 4·7·8  — slow nebula / particle bloom
}

extension BreathSession {
    static let all: [BreathSession] = [

        BreathSession(
            name   : "4 · 4 · 6",
            tagline: "Vagal activation",
            science: "The extended exhale stimulates the vagus nerve, slowing heart rate within 60–90 seconds.",
            accent : Color(red: 0.38, green: 0.60, blue: 1.00),
            phases : [
                BreathPhase(type: .inhale, label: "Inhale", seconds: 4),
                BreathPhase(type: .hold,   label: "Hold",   seconds: 4),
                BreathPhase(type: .exhale, label: "Exhale", seconds: 6),
            ],
            visualStyle: .ripple
        ),

        BreathSession(
            name   : "Box Breathing",
            tagline: "Neural balance",
            science: "Equal phases across all four beats create rapid nervous system equilibrium. Used in high-pressure environments worldwide.",
            accent : Color(red: 0.62, green: 0.42, blue: 1.00),
            phases : [
                BreathPhase(type: .inhale, label: "Inhale", seconds: 4),
                BreathPhase(type: .hold,   label: "Hold",   seconds: 4),
                BreathPhase(type: .exhale, label: "Exhale", seconds: 4),
                BreathPhase(type: .hold,   label: "Hold",   seconds: 4),
            ],
            visualStyle: .box
        ),

        BreathSession(
            name   : "Physiological Sigh",
            tagline: "Fastest reset",
            science: "A double inhale re-inflates collapsed alveoli. The long exhale releases CO₂ rapidly — the fastest scientifically validated acute stress reducer.",
            accent : Color(red: 0.22, green: 0.82, blue: 0.66),
            phases : [
                BreathPhase(type: .inhale, label: "Inhale",  seconds: 4),
                BreathPhase(type: .inhale, label: "Sigh in", seconds: 2),
                BreathPhase(type: .exhale, label: "Exhale",  seconds: 8),
            ],
            visualStyle: .sigh
        ),

        BreathSession(
            name   : "4 · 7 · 8",
            tagline: "Deep calm",
            science: "The extended hold builds CO₂ tolerance and amplifies the parasympathetic response when released — deeply sedating.",
            accent : Color(red: 0.95, green: 0.72, blue: 0.32),
            phases : [
                BreathPhase(type: .inhale, label: "Inhale", seconds: 4),
                BreathPhase(type: .hold,   label: "Hold",   seconds: 7),
                BreathPhase(type: .exhale, label: "Exhale", seconds: 8),
            ],
            visualStyle: .deepCalm
        ),
    ]
}

// MARK: - Audio Engine

final class BreathSoundEngine {
    private let engine     = AVAudioEngine()
    private let player     = AVAudioPlayerNode()
    private let sampleRate : Double = 44100

    init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 1.0
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
        player.play()
    }

    func play(phase: BreathPhaseType, duration: Double) {
        guard phase == .inhale || phase == .exhale else { return }
        let format     = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let samples  = buffer.floatChannelData![0]
        let isInhale = (phase == .inhale)
        var filtered : Float = 0

        for i in 0..<Int(frameCount) {
            let t = Double(i) / Double(frameCount)
            let envelope: Float

            if isInhale {
                let rise = smoothstep(0.0, 0.40, t)
                let tail = 1.0 - smoothstep(0.80, 1.0, t)
                envelope = Float(rise * tail) * 0.55
            } else {
                let peak = smoothstep(0.0, 0.20, t)
                let fall = 1.0 - smoothstep(0.30, 1.0, t)
                envelope = Float(peak * fall)
            }

            let noise = Float.random(in: -1...1)
            filtered  = 0.955 * filtered + 0.045 * noise
            samples[i] = filtered * envelope * 0.22
        }

        player.scheduleBuffer(buffer)
    }

    func stop() { player.stop(); engine.stop() }

    private func smoothstep(_ e0: Double, _ e1: Double, _ x: Double) -> Double {
        let t = max(0, min(1, (x - e0) / (e1 - e0)))
        return t * t * (3 - 2 * t)
    }
}

// MARK: - Guided Breathing View

struct GuidedBreathingView: View {
    let session: BreathSession

    @Environment(\.dismiss) private var dismiss
    private let audio = BreathSoundEngine()

    // Session state
    @State private var currentPhaseIndex : Int     = 0
    @State private var secondsRemaining  : Int     = 0
    @State private var cycleCount        : Int     = 0
    @State private var isRunning         : Bool    = false
    @State private var circleScale       : CGFloat = 0.36
    @State private var midScale          : CGFloat = 0.36
    @State private var outerScale        : CGFloat = 0.36
    @State private var glowOpacity       : Double  = 0.18
    @State private var labelOpacity      : Double  = 1.0
    @State private var timer             : Timer?  = nil
    @State private var sessionAppeared   : Bool    = false

    // Box visual
    @State private var boxRotation       : Double  = 0
    @State private var boxCornerRadius   : CGFloat = 8

    // Sigh visual
    // sighFill: 0.0 → 0.80 (inhale) → 1.0 (sigh in) → 0.0 (exhale)
    @State private var sighFill          : CGFloat = 0.0

    // Nebula visual
    @State private var nebulaScale       : CGFloat = 0.5
    @State private var nebulaOpacity     : Double  = 0.3

    private var phase  : BreathPhase { session.phases[currentPhaseIndex] }
    private var accent : Color       { session.accent }

    private func phaseAnimation(forDuration dur: Double) -> Animation {
        .timingCurve(0.45, 0.0, 0.55, 1.0, duration: dur)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.07).ignoresSafeArea()

            RadialGradient(
                colors: [accent.opacity(glowOpacity), Color.clear],
                center: .center, startRadius: 0, endRadius: 380
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.6), value: glowOpacity)

            sessionLayer
        }
        .navigationBarHidden(true)
        .dynamicTypeSize(.xSmall ... .accessibility1)
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.82)) {
                sessionAppeared = true
            }
        }
        .onDisappear { stopSession() }
    }

    // MARK: - Session Layer

    var sessionLayer: some View {
        VStack(spacing: 0) {

            // Nav bar
            HStack {
                Button(action: { stopSession(); dismiss() }) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.06)).frame(width: 36, height: 36)
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                    }
                }
                Spacer()
                VStack(spacing: 3) {
                    Text(session.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.80))
                    Text(session.tagline.uppercased())
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(2.5)
                        .foregroundColor(accent.opacity(0.55))
                }
                Spacer()
                ZStack {
                    Circle().fill(Color.white.opacity(0.06)).frame(width: 36, height: 36)
                    if cycleCount > 0 {
                        Text("\(cycleCount)")
                            .font(.system(size: 13, weight: .light, design: .monospaced))
                            .monospacedDigit()
                            .foregroundColor(.white.opacity(0.42))
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .light))
                            .foregroundColor(.white.opacity(0.30))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)

            Spacer()

            // ── Visual section: sigh gets its own stacked layout ──
            if session.visualStyle == .sigh {
                sighSessionContent
                    .opacity(sessionAppeared ? 1 : 0)
                    .scaleEffect(sessionAppeared ? 1 : 0.92)
                    .animation(.spring(response: 0.65, dampingFraction: 0.82), value: sessionAppeared)
            } else {
                ZStack {
                    switch session.visualStyle {
                    case .ripple:   rippleVisual
                    case .box:      boxVisual
                    case .deepCalm: deepCalmVisual
                    default:        EmptyView()
                    }
                    VStack(spacing: 5) {
                        Text(isRunning ? phase.label.uppercased() : "READY")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(3.5)
                            .foregroundColor(.white.opacity(0.55))
                        if isRunning {
                            Text("\(secondsRemaining)")
                                .font(.system(size: 48, weight: .ultraLight, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(.white.opacity(0.90))
                                .contentTransition(.numericText(countsDown: true))
                                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: secondsRemaining)
                        } else {
                            Text("—")
                                .font(.system(size: 48, weight: .ultraLight))
                                .foregroundColor(.white.opacity(0.25))
                        }
                    }
                    .opacity(labelOpacity)
                }
                .frame(width: 306, height: 306)
                .opacity(sessionAppeared ? 1 : 0)
                .scaleEffect(sessionAppeared ? 1 : 0.88)
                .animation(.spring(response: 0.65, dampingFraction: 0.82), value: sessionAppeared)
            }

            Spacer()

            // Science note
            Text(session.science)
                .font(.footnote)
                .fontWeight(.light)
                .foregroundColor(.white.opacity(0.28))
                .multilineTextAlignment(.center)
                .lineSpacing(4.5)
                .padding(.horizontal, 38)
                .padding(.bottom, 20)

            if isRunning {
                HStack(spacing: 8) {
                    ForEach(0..<session.phases.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPhaseIndex
                                  ? accent
                                  : i < currentPhaseIndex
                                    ? accent.opacity(0.35)
                                    : Color.white.opacity(0.12))
                            .frame(width: i == currentPhaseIndex ? 24 : 8, height: 5)
                            .animation(.spring(response: 0.42, dampingFraction: 0.78), value: currentPhaseIndex)
                    }
                }
                .padding(.bottom, 16)

                Button(action: { stopSession() }) {
                    Text("End session")
                        .font(.subheadline)
                        .fontWeight(.light)
                        .foregroundColor(.white.opacity(0.35))
                        .frame(height: 44)
                }
                .padding(.bottom, 24)

            } else {
                Button(action: startSession) {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Begin")
                            .font(.body)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(Color(red: 0.05, green: 0.05, blue: 0.10))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(LinearGradient(
                                colors: [accent, accent.opacity(0.70)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                    )
                    .shadow(color: accent.opacity(0.38), radius: 18, x: 0, y: 8)
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
            }
        }
    }

    // MARK: - Sigh Session Content (text above, pill below — zero overlap)

    var sighSessionContent: some View {
        VStack(spacing: 0) {

            // ── Phase text block (fixed height so pill doesn't shift) ──
            VStack(spacing: 6) {
                Text(isRunning ? phase.label.uppercased() : "READY")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(4.5)
                    .foregroundColor(.white.opacity(0.48))
                    .animation(.easeInOut(duration: 0.3), value: phase.label)

                Group {
                    if isRunning {
                        Text("\(secondsRemaining)")
                            .font(.system(size: 56, weight: .ultraLight, design: .monospaced))
                            .monospacedDigit()
                            .foregroundColor(.white.opacity(0.88))
                            .contentTransition(.numericText(countsDown: true))
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: secondsRemaining)
                    } else {
                        Text("—")
                            .font(.system(size: 56, weight: .ultraLight))
                            .foregroundColor(.white.opacity(0.20))
                    }
                }

                // Phase hint — fixed space so layout stays stable
                Text(isRunning ? sighPhaseHint : " ")
                    .font(.system(size: 12, weight: .light))
                    .foregroundColor(.white.opacity(0.32))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .animation(.easeInOut(duration: 0.4), value: phase.label)
            }
            .opacity(labelOpacity)
            .frame(height: 130)

            Spacer().frame(height: 18)

            // ── Pill gauge ──
            sighVisual
        }
    }

    private var sighPhaseHint: String {
        switch phase.label {
        case "Inhale":  return "Breathe in slowly through your nose"
        case "Sigh in": return "Top it up — one more sharp sniff"
        case "Exhale":  return "Long release through your mouth"
        default:        return " "
        }
    }

    // MARK: - Sigh Visual (lung gauge)
    //
    // Pill geometry constants
    // All sizes in points; ZStack origin = pill center.
    //   top    = -pillH/2
    //   bottom = +pillH/2
    //   80% mark from bottom → y = -(pillH * 0.80 - pillH/2) = pillH/2 - pillH*0.80

    private let pillW : CGFloat = 72    // inner liquid width
    private let pillH : CGFloat = 204   // inner liquid height
    private let outerW: CGFloat = 92    // outer decorative ring width
    private let outerH: CGFloat = 224   // outer decorative ring height

    var sighVisual: some View {
        let cornerR: CGFloat = outerW / 2      // full capsule radius

        // Fill surface Y: moves up as sighFill increases
        let fillTopY: CGFloat = pillH / 2 - pillH * sighFill  // = 102 at 0%, -102 at 100%

        return ZStack {

            // ── Background ambient glow — expands with fill ──
            Capsule()
                .fill(
                    RadialGradient(
                        colors: [
                            accent.opacity(0.10 + Double(sighFill) * 0.28),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: outerW
                    )
                )
                .frame(width: outerW * 2.4, height: outerH * 1.20)
                .blur(radius: 26)
                .animation(.easeInOut(duration: 0.8), value: sighFill)

            // ── Outer decorative capsule ring ──
            RoundedRectangle(cornerRadius: cornerR)
                .strokeBorder(accent.opacity(0.13), lineWidth: 1)
                .frame(width: outerW, height: outerH)

            // ── Inner accent ring (glows with fill) ──
            RoundedRectangle(cornerRadius: cornerR - 5)
                .strokeBorder(
                    accent.opacity(0.22 + Double(sighFill) * 0.18),
                    lineWidth: 1
                )
                .frame(width: outerW - 10, height: outerH - 10)
                .animation(.easeInOut(duration: 0.6), value: sighFill)

            // ── Dark pill background ──
            RoundedRectangle(cornerRadius: cornerR - 10)
                .fill(Color.white.opacity(0.028))
                .frame(width: pillW, height: pillH)

            // ── Liquid fill — single layer, seamless gradient ──
            // Full-height gradient always defined; clip height drives the fill level.
            // Bottom = deep accent, top-20% = bright white-green (sigh zone always baked in).
            GeometryReader { _ in
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    Gradient.Stop(color: Color.white.opacity(0.80), location: 0.00),
                                    Gradient.Stop(color: accent.opacity(0.95),      location: 0.20),
                                    Gradient.Stop(color: accent,                    location: 0.30),
                                    Gradient.Stop(color: accent.opacity(0.80),      location: 1.00),
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: pillH * sighFill)
                        .animation(
                            phaseAnimation(forDuration: Double(phase.seconds)),
                            value: sighFill
                        )
                }
            }
            .frame(width: pillW, height: pillH)
            .clipShape(RoundedRectangle(cornerRadius: cornerR - 10))



            // ── Fill surface shimmer — follows fill top ──
            // Only visible when there's liquid
            if sighFill > 0.03 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.75), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 12
                        )
                    )
                    .frame(width: 24, height: 24)
                    .offset(y: fillTopY)
                    .blur(radius: 3)
                    .animation(
                        phaseAnimation(forDuration: Double(phase.seconds)),
                        value: sighFill
                    )

                // Wider diffuse shimmer ring at surface
                Capsule()
                    .fill(accent.opacity(0.28))
                    .frame(width: pillW - 8, height: 2)
                    .offset(y: fillTopY)
                    .blur(radius: 1.5)
                    .animation(
                        phaseAnimation(forDuration: Double(phase.seconds)),
                        value: sighFill
                    )
            }

            // ── Specular highlight on left edge of pill (always visible) ──
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.10), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: pillW * 0.22, height: pillH * 0.55)
                .offset(x: -(pillW * 0.32), y: -(pillH * 0.10))

            // ── Subtle tick marks along right edge ──
            ForEach([0.25, 0.50, 0.75], id: \.self) { pct in
                let tickY = pillH / 2 - pillH * CGFloat(pct)
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 0.5)
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 4, height: 1)
                    Spacer().frame(width: 4)
                }
                .frame(width: outerW + 8)
                .offset(y: tickY)
            }
        }
        .frame(width: outerW + 60, height: outerH + 20)
    }

    // MARK: - OTHER VISUALS (ripple, box, deepCalm)

    var rippleVisual: some View {
        ZStack {
            ForEach([0, 1, 2], id: \.self) { i in
                Circle()
                    .strokeBorder(accent.opacity(0.08 - Double(i) * 0.02), lineWidth: 1)
                    .frame(width: CGFloat(200 + i * 52), height: CGFloat(200 + i * 52))
                    .scaleEffect(outerScale * 0.85 + 0.15 + CGFloat(i) * 0.04)
                    .animation(
                        phaseAnimation(forDuration: Double(phase.seconds) * (1.0 + Double(i) * 0.08)),
                        value: outerScale
                    )
            }
            Circle()
                .strokeBorder(
                    AngularGradient(
                        colors: [accent.opacity(0.80), accent.opacity(0.15), accent.opacity(0.80)],
                        center: .center
                    ),
                    lineWidth: 1.5
                )
                .frame(width: 190, height: 190)
                .scaleEffect(midScale * 0.90 + 0.10)
                .rotationEffect(.degrees(isRunning ? 360 : 0))
                .animation(.linear(duration: 18).repeatForever(autoreverses: false), value: isRunning)
                .animation(phaseAnimation(forDuration: Double(phase.seconds) * 1.03), value: midScale)

            Circle()
                .fill(RadialGradient(
                    colors: [accent.opacity(0.65), accent.opacity(0.18)],
                    center: .center, startRadius: 0, endRadius: 76
                ))
                .frame(width: 152, height: 152)
                .scaleEffect(circleScale)
                .animation(phaseAnimation(forDuration: Double(phase.seconds)), value: circleScale)

            Circle()
                .fill(RadialGradient(
                    colors: [Color.white.opacity(0.16), Color.clear],
                    center: UnitPoint(x: 0.36, y: 0.28), startRadius: 0, endRadius: 55
                ))
                .frame(width: 152, height: 152)
                .scaleEffect(circleScale)
                .animation(phaseAnimation(forDuration: Double(phase.seconds)), value: circleScale)
        }
    }

    var boxVisual: some View {
        ZStack {
            RoundedRectangle(cornerRadius: boxCornerRadius * 3)
                .strokeBorder(accent.opacity(0.12), lineWidth: 1)
                .frame(width: 260, height: 260)
                .rotationEffect(.degrees(boxRotation))
                .animation(.linear(duration: 16).repeatForever(autoreverses: false), value: boxRotation)
                .scaleEffect(outerScale * 0.88 + 0.12)
                .animation(phaseAnimation(forDuration: Double(phase.seconds) * 1.06), value: outerScale)

            RoundedRectangle(cornerRadius: boxCornerRadius * 1.5)
                .strokeBorder(
                    LinearGradient(
                        colors: [accent.opacity(0.60), accent.opacity(0.20), accent.opacity(0.60)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .frame(width: 190, height: 190)
                .scaleEffect(midScale * 0.90 + 0.10)
                .animation(phaseAnimation(forDuration: Double(phase.seconds) * 1.02), value: midScale)

            RoundedRectangle(cornerRadius: boxCornerRadius)
                .fill(LinearGradient(
                    colors: [accent.opacity(0.65), accent.opacity(0.25)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .frame(width: 130, height: 130)
                .scaleEffect(circleScale)
                .animation(phaseAnimation(forDuration: Double(phase.seconds)), value: circleScale)
                .animation(.easeInOut(duration: 1.2), value: boxCornerRadius)

            ForEach(0..<4, id: \.self) { i in
                let angle = Double(i) * 90.0 - 45.0
                Circle()
                    .fill(accent.opacity(0.55))
                    .frame(width: 5, height: 5)
                    .shadow(color: accent.opacity(0.8), radius: 4)
                    .offset(x: cos(angle * .pi / 180) * 95 * circleScale,
                            y: sin(angle * .pi / 180) * 95 * circleScale)
                    .animation(phaseAnimation(forDuration: Double(phase.seconds)), value: circleScale)
            }
        }
        .onAppear { boxRotation = 360 }
    }

    var deepCalmVisual: some View {
        ZStack {
            ForEach([0, 1, 2], id: \.self) { i in
                Circle()
                    .fill(RadialGradient(
                        colors: [accent.opacity(0.08 - Double(i) * 0.02), Color.clear],
                        center: .center, startRadius: 0, endRadius: 140
                    ))
                    .frame(width: CGFloat(180 + i * 40), height: CGFloat(180 + i * 40))
                    .scaleEffect(nebulaScale * (1.0 + CGFloat(i) * 0.12))
                    .opacity(nebulaOpacity - Double(i) * 0.08)
                    .animation(
                        .easeInOut(duration: Double(phase.seconds) * (1.2 + Double(i) * 0.15)),
                        value: nebulaScale
                    )
            }

            ForEach(0..<8, id: \.self) { i in
                let angle = Double(i) * 45.0
                let r     = 108.0 * Double(nebulaScale)
                Circle()
                    .fill(accent.opacity(i % 2 == 0 ? 0.55 : 0.25))
                    .frame(width: i % 2 == 0 ? 3 : 2, height: i % 2 == 0 ? 3 : 2)
                    .shadow(color: accent.opacity(0.7), radius: 3)
                    .offset(x: CGFloat(cos(angle * .pi / 180) * r),
                            y: CGFloat(sin(angle * .pi / 180) * r))
                    .rotationEffect(.degrees(isRunning ? 360 : 0))
                    .animation(
                        .linear(duration: 24 + Double(i) * 2).repeatForever(autoreverses: false),
                        value: isRunning
                    )
            }

            Circle()
                .fill(RadialGradient(
                    colors: [accent.opacity(0.55), accent.opacity(0.10)],
                    center: .center, startRadius: 0, endRadius: 80
                ))
                .frame(width: 160, height: 160)
                .scaleEffect(circleScale)
                .animation(.easeInOut(duration: Double(phase.seconds)), value: circleScale)

            Circle()
                .fill(Color.white.opacity(0.20))
                .frame(width: 8, height: 8)
                .shadow(color: accent.opacity(0.90), radius: 8)
                .scaleEffect(circleScale * 0.8 + 0.4)
                .animation(.easeInOut(duration: Double(phase.seconds)), value: circleScale)
        }
    }

    // MARK: - Session Logic

    func startSession() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        isRunning         = true
        currentPhaseIndex = 0
        cycleCount        = 0
        activatePhase()
    }

    func activatePhase() {
        let p = session.phases[currentPhaseIndex]
        secondsRemaining = p.seconds

        // ── Sound fires FIRST — eliminates perceived delay ──
        audio.play(phase: p.type, duration: Double(p.seconds))
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        // ── Visual state per technique ──
        if session.visualStyle == .sigh {
            // Explicit withAnimation so SwiftUI continues from current sighFill value
            // rather than restarting — this makes inhale→sigh in→exhale fully seamless.
            let targetFill: CGFloat
            switch p.label {
            case "Inhale":  targetFill = 0.80
            case "Sigh in": targetFill = 1.00
            default:        targetFill = 0.00   // Exhale: full drain
            }
            withAnimation(phaseAnimation(forDuration: Double(p.seconds))) {
                sighFill = targetFill
            }
            glowOpacity = p.label == "Exhale" ? 0.10 : 0.38
        } else {
            let targetScale: CGFloat = p.type == .exhale ? 0.36 : 1.0
            if p.type == .inhale || p.type == .exhale {
                circleScale = targetScale
                midScale    = targetScale
                outerScale  = targetScale
            }

            if session.visualStyle == .deepCalm {
                nebulaScale   = p.type == .exhale ? 0.45 : 1.0
                nebulaOpacity = p.type == .exhale ? 0.25 : 0.55
            }

            if session.visualStyle == .box {
                switch p.type {
                case .inhale: boxCornerRadius = 65
                case .hold:   boxCornerRadius = 8
                case .exhale: boxCornerRadius = 65
                }
            }

            glowOpacity = p.type == .inhale ? 0.45 : p.type == .hold ? 0.38 : 0.14
        }

        // Label crossfade
        withAnimation(.easeInOut(duration: 0.22)) { labelOpacity = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            withAnimation(.easeInOut(duration: 0.22)) { labelOpacity = 1 }
        }

        // Countdown timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if secondsRemaining > 1 {
                secondsRemaining -= 1
            } else {
                timer?.invalidate()
                advancePhase()
            }
        }
    }

    func advancePhase() {
        let next = (currentPhaseIndex + 1) % session.phases.count
        if next == 0 {
            cycleCount += 1
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        currentPhaseIndex = next
        activatePhase()
    }

    func stopSession() {
        timer?.invalidate()
        timer         = nil
        isRunning     = false
        circleScale   = 0.36
        midScale      = 0.36
        outerScale    = 0.36
        sighFill      = 0.0
        nebulaScale   = 0.5
        nebulaOpacity = 0.3
        glowOpacity   = 0.18
        audio.stop()
    }

    func stepColor(for type: BreathPhaseType?) -> Color {
        switch type {
        case .inhale: return accent
        case .hold:   return Color.white.opacity(0.60)
        case .exhale: return accent.opacity(0.65)
        case nil:     return accent
        }
    }
}

// MARK: - Technique Selection Card (expandable dropdown)

struct BreathSessionCard: View {
    let session : BreathSession
    let accent  : Color

    @State private var expanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // ── Header (always visible) ──
            Button(action: {
                withAnimation(.spring(response: 0.44, dampingFraction: 0.82)) {
                    expanded.toggle()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }) {
                HStack(spacing: 14) {
                    ZStack {
                        switch session.visualStyle {
                        case .ripple:
                            Circle()
                                .strokeBorder(session.accent.opacity(0.30), lineWidth: 1.5)
                                .frame(width: 34, height: 34)
                            Circle()
                                .fill(session.accent.opacity(0.65))
                                .frame(width: 18, height: 18)
                        case .box:
                            RoundedRectangle(cornerRadius: 5)
                                .strokeBorder(session.accent.opacity(0.30), lineWidth: 1.5)
                                .frame(width: 32, height: 32)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(session.accent.opacity(0.55))
                                .frame(width: 18, height: 18)
                        case .sigh:
                            Ellipse()
                                .strokeBorder(session.accent.opacity(0.30), lineWidth: 1.5)
                                .frame(width: 22, height: 36)
                            Ellipse()
                                .fill(LinearGradient(
                                    colors: [session.accent.opacity(0.80), session.accent.opacity(0.30)],
                                    startPoint: .bottom, endPoint: .top
                                ))
                                .frame(width: 14, height: 28)
                        case .deepCalm:
                            Circle()
                                .fill(RadialGradient(
                                    colors: [session.accent.opacity(0.50), Color.clear],
                                    center: .center, startRadius: 0, endRadius: 18
                                ))
                                .frame(width: 36, height: 36)
                            Circle()
                                .fill(Color.white.opacity(0.20))
                                .frame(width: 5, height: 5)
                                .shadow(color: session.accent, radius: 4)
                        }
                    }
                    .frame(width: 40)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(session.name)
                                .font(.callout)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.88))
                            Text(session.tagline)
                                .font(.caption)
                                .fontWeight(.regular)
                                .foregroundColor(session.accent.opacity(0.65))
                        }
                        HStack(spacing: 6) {
                            ForEach(0..<session.phases.count, id: \.self) { i in
                                let p = session.phases[i]
                                Text("\(p.label) \(p.seconds)s")
                                    .font(.system(size: 10, weight: .light))
                                    .foregroundColor(.white.opacity(p.type == .hold ? 0.32 : 0.52))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(Color.white.opacity(p.type == .hold ? 0.04 : 0.07)))
                            }
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .light))
                        .foregroundColor(session.accent.opacity(0.55))
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: expanded)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
            .buttonStyle(PlainButtonStyle())

            // ── Expanded panel ──
            if expanded {
                VStack(alignment: .leading, spacing: 0) {

                    Rectangle()
                        .fill(LinearGradient(
                            colors: [session.accent.opacity(0.35), Color.white.opacity(0.05)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(height: 0.75)
                        .padding(.horizontal, 18)

                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(session.phases.enumerated()), id: \.offset) { i, p in
                            HStack(alignment: .top, spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(cardStepColor(for: p.type).opacity(0.12))
                                        .frame(width: 32, height: 32)
                                    Circle()
                                        .strokeBorder(cardStepColor(for: p.type).opacity(0.25), lineWidth: 1)
                                        .frame(width: 32, height: 32)
                                    Text("\(i + 1)")
                                        .font(.system(size: 11, weight: .light, design: .monospaced))
                                        .foregroundColor(cardStepColor(for: p.type).opacity(0.85))
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(p.label)
                                            .font(.system(size: 15, weight: .regular))
                                            .foregroundColor(.white.opacity(0.85))
                                        Text("·")
                                            .foregroundColor(.white.opacity(0.20))
                                        Text("\(p.seconds)s")
                                            .font(.system(size: 13, weight: .light, design: .monospaced))
                                            .foregroundColor(cardStepColor(for: p.type).opacity(0.75))
                                    }
                                    Text(cardStepHint(for: p.type))
                                        .font(.system(size: 12, weight: .light))
                                        .foregroundColor(.white.opacity(0.35))
                                        .lineSpacing(3)
                                }

                                Spacer()

                                Capsule()
                                    .fill(cardStepColor(for: p.type).opacity(0.28))
                                    .frame(width: CGFloat(p.seconds) * 5, height: 3)
                                    .frame(maxWidth: 50, alignment: .leading)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 16)
                    .padding(.bottom, 6)

                    Text(session.science)
                        .font(.system(size: 11, weight: .light))
                        .foregroundColor(.white.opacity(0.28))
                        .lineSpacing(4)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)

                    NavigationLink(destination: GuidedBreathingView(session: session)) {
                        HStack(spacing: 8) {
                            Image(systemName: "wind")
                                .font(.system(size: 13, weight: .medium))
                            Text("Breath Along")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(Color(red: 0.05, green: 0.05, blue: 0.10))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(LinearGradient(
                                    colors: [session.accent, session.accent.opacity(0.70)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                        )
                        .shadow(color: session.accent.opacity(0.35), radius: 12, x: 0, y: 5)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(expanded ? 0.08 : 0.05), Color.clear],
                        startPoint: .top, endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                )
                .overlay(
                    HStack {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(LinearGradient(
                                colors: [
                                    session.accent.opacity(expanded ? 0.65 : 0.0),
                                    session.accent.opacity(expanded ? 0.15 : 0.0)
                                ],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: 3)
                            .padding(.vertical, 14)
                        Spacer()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .animation(.easeInOut(duration: 0.3), value: expanded)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(
                            expanded ? session.accent.opacity(0.20) : Color.white.opacity(0.07),
                            lineWidth: expanded ? 1.2 : 0.8
                        )
                        .animation(.easeInOut(duration: 0.25), value: expanded)
                )
        )
        .shadow(
            color: expanded ? session.accent.opacity(0.08) : Color.black.opacity(0.10),
            radius: expanded ? 14 : 7,
            x: 0, y: expanded ? 5 : 3
        )
        .animation(.spring(response: 0.44, dampingFraction: 0.82), value: expanded)
    }

    private func cardStepColor(for type: BreathPhaseType) -> Color {
        switch type {
        case .inhale: return session.accent
        case .hold:   return Color.white.opacity(0.60)
        case .exhale: return session.accent.opacity(0.65)
        }
    }

    private func cardStepHint(for type: BreathPhaseType) -> String {
        switch type {
        case .inhale: return "Through your nose, slow and steady"
        case .hold:   return "Stay still — let it settle"
        case .exhale: return "Through your mouth, longer than the inhale"
        }
    }
}

#Preview {
    NavigationStack {
        GuidedBreathingView(session: BreathSession.all[2])
    }
}

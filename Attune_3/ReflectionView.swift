//
//  ReflectionView.swift
//  Attune_3
//

import SwiftUI

// MARK: - Insight Logic

private struct InsightContent {
    let headline  : String
    let detail    : String
    let suggestion: String?  // nil when score ≥ 80%
}

// Score-adaptive copy. Four bands. Minimal, direct, non-preachy.
private func scoreInsight(ratio: Double, dominant: ResponsePattern) -> InsightContent {

    // ── ≥ 80%  genuine presence ───────────────────────────────────────────────
    if ratio >= 0.80 {
        return InsightContent(
            headline  : dominant == .validating
                        ? "You held space\nexceptionally well."
                        : "You showed up\nfor them.",
            detail    : "Presence was your default — not advice, not reassurance. That's the rarest thing to offer someone in a hard moment.",
            suggestion: nil
        )
    }

    // ── 60–79%  mostly there, one clear edge ─────────────────────────────────
    if ratio >= 0.60 {
        switch dominant {
        case .fixing:
            return InsightContent(
                headline  : "You cared, and\nit showed.",
                detail    : "Most responses landed. A few moved toward solving before the feeling had space to exist.",
                suggestion: "Before offering anything, ask one open question. That gap between hearing and responding is where attunement lives."
            )
        case .normalizing:
            return InsightContent(
                headline  : "You reached for\nconnection.",
                detail    : "Normalizing reduces isolation — and you did it well. Where it missed, it shortened the weight of what they were carrying.",
                suggestion: "Shift from \"I've felt that too\" toward \"tell me more about what that's like for you.\" Keep the focus on them."
            )
        case .dismissing:
            return InsightContent(
                headline  : "You were mostly\npresent.",
                detail    : "More often than not, you held space. The moments that didn't land tended to reassure before the feeling was fully heard.",
                suggestion: "Try reflecting back what you heard before responding. Even one sentence slows you down enough to land beside them."
            )
        default:
            return InsightContent(
                headline  : "You made room\nmore than most.",
                detail    : "Most responses opened space rather than closing it. A few moments could have gone deeper — but the foundation is there.",
                suggestion: "When someone goes quiet after sharing, resist filling the silence. That pause is usually them processing."
            )
        }
    }

    // ── 40–59%  honest split ─────────────────────────────────────────────────
    if ratio >= 0.40 {
        switch dominant {
        case .fixing:
            return InsightContent(
                headline  : "You leaned toward\nsolutions.",
                detail    : "About half the responses arrived before the emotion had room. Fixing is a form of care — but it can close a conversation that needed to stay open.",
                suggestion: "Wait five seconds before responding to something hard. What comes out after that pause is usually better."
            )
        case .normalizing:
            return InsightContent(
                headline  : "You softened\nthe moment.",
                detail    : "Reaching for \"that's normal\" is kind — but it repeatedly moved away from the specific weight of what each person was carrying.",
                suggestion: "Drop the comparison. \"That sounds really hard. Tell me more.\" You don't need to relate — just stay."
            )
        case .dismissing:
            return InsightContent(
                headline  : "You moved past\nthe feeling.",
                detail    : "Several responses redirected before the feeling had room. Discomfort with someone else's pain often shows up as a rush to resolve it.",
                suggestion: "Reflect before you respond. \"So you're feeling…\" slows you down enough to actually land beside them."
            )
        case .distracting:
            return InsightContent(
                headline  : "You reached for\nrelief.",
                detail    : "When things got heavy, a few responses moved toward lightening the moment. Presence was what was needed — not an exit.",
                suggestion: "Ask yourself before responding: is this for them, or to reduce my own discomfort? The answer shapes what you say."
            )
        default:
            return InsightContent(
                headline  : "You were finding\nyour footing.",
                detail    : "Some responses landed with real presence. Others moved away from the emotion before it had room. That tension is where the practice is.",
                suggestion: "Notice which situations feel most uncomfortable to sit with. That discomfort is pointing to your edge."
            )
        }
    }

    // ── < 40%  direct, no judgment ───────────────────────────────────────────
    switch dominant {
    case .fixing:
        return InsightContent(
            headline  : "Your instinct is\nto solve.",
            detail    : "Most responses moved quickly toward fixing. It comes from care — but it tends to arrive before someone feels heard.",
            suggestion: "Don't say anything for ten seconds. Then ask one question instead of offering one answer. \"What do you need right now?\" is enough."
        )
    case .normalizing:
        return InsightContent(
            headline  : "You reached for\ncommon ground.",
            detail    : "Normalizing dominated. It reduces isolation — but it moved away from the specific weight of what each person was carrying.",
            suggestion: "Drop the comparison entirely. \"That sounds really hard\" and nothing else is more connecting than any relatability you can offer."
        )
    case .dismissing:
        return InsightContent(
            headline  : "You redirected\nthe feeling.",
            detail    : "Most responses moved the conversation away from the emotion — through reassurance, logic, or reframing.",
            suggestion: "Practice letting someone be in pain without trying to end it. Saying \"I hear you\" and staying silent is a skill."
        )
    case .distracting:
        return InsightContent(
            headline  : "You reached for\nrelief.",
            detail    : "Responses consistently moved toward lightening the moment. It signals to the other person that their pain is too much to stay with.",
            suggestion: "Stay one beat longer than feels comfortable. That one choice — repeated — is how the habit breaks."
        )
    default:
        return InsightContent(
            headline  : "There's space\nto grow here.",
            detail    : "Most responses moved away from the emotion rather than toward it. That's a skill gap — and skill gaps close with practice.",
            suggestion: "Before responding, ask: does this open space for them, or close it? That one question is the whole practice."
        )
    }
}

// MARK: - ReflectionView

struct ReflectionView: View {
    @Environment(\.dismiss) private var dismiss

    let totalScenarios     : Int
    let alignedCount       : Int
    let dominantPattern    : ResponsePattern
    let dominantMissed     : ResponsePattern
    let patternCounts      : [ResponsePattern: Int]
    let missedPatternCounts: [ResponsePattern: Int]
    var onGoHome           : (() -> Void)? = nil  // called to also pop PracticeView

    @State private var restartPractice = false
    @StateObject private var engine    = AuraEngine()

    @State private var ringProgress : CGFloat = 0
    @State private var auraVisible  = false
    @State private var phase1       = false
    @State private var phase2       = false
    @State private var phase3       = false
    @State private var phase4       = false

    @ScaledMetric(relativeTo: .title)  private var headlineSize : CGFloat = 28
    @ScaledMetric(relativeTo: .title3) private var scoreFontSize: CGFloat = 22

    private var ratio: Double {
        totalScenarios > 0 ? Double(alignedCount) / Double(totalScenarios) : 0
    }

    // Insight uses dominant missed pattern for low scores — more honest
    private var insight: InsightContent {
        scoreInsight(ratio: ratio, dominant: ratio >= 0.60 ? dominantPattern : dominantMissed)
    }

    // Badge shows blind-spot pattern when score < 60%, overall style when >= 60%
    private var badgePattern: ResponsePattern {
        ratio >= 0.60 ? dominantPattern : dominantMissed
    }

    private var auraState: AuraState {
        switch ratio {
        case 0.8...1.0: return .supportive
        case 0.4..<0.8: return .neutral
        default:        return .calm
        }
    }
    private var scoreColor: Color {
        switch ratio {
        case 0.8...1.0: return Color(red: 0.22, green: 0.88, blue: 0.66)
        case 0.6..<0.8: return Color(red: 0.55, green: 0.72, blue: 1.00)
        case 0.4..<0.6: return Color(red: 0.95, green: 0.80, blue: 0.35)
        default:        return Color(red: 0.95, green: 0.50, blue: 0.35)
        }
    }
    private var percentText: String { "\(Int(ratio * 100))%" }

    var body: some View {
        ZStack {
            backgroundLayer

            NavigationLink(destination: PracticeView(), isActive: $restartPractice) {
                EmptyView()
            }

            VStack(spacing: 0) {

                // MARK: Nav bar
                HStack {
                    Button(action: { dismiss() }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.06))
                                .frame(width: 36, height: 36)
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.48))
                        }
                    }

                    Spacer()

                    Text("REFLECTION")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(4)
                        .foregroundColor(.white.opacity(0.38))

                    Spacer()

                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        dismiss()                          // pop ReflectionView
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onGoHome?()                    // pop PracticeView → back to HomeView
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.06))
                                .frame(width: 36, height: 36)
                            Image(systemName: "house")
                                .font(.system(size: 13, weight: .light))
                                .foregroundColor(.white.opacity(0.48))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // MARK: Aura + ring — no text inside
                        ZStack {
                            AuraView(engine: engine, size: 124)
                                .opacity(auraVisible ? 1 : 0)
                                .animation(.easeOut(duration: 0.9), value: auraVisible)

                            Circle()
                                .trim(from: 0, to: ringProgress)
                                .stroke(
                                    AngularGradient(
                                        colors: [scoreColor.opacity(0.06), scoreColor.opacity(0.92)],
                                        center: .center
                                    ),
                                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                                )
                                .frame(width: 168, height: 168)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeOut(duration: 1.8).delay(0.28), value: ringProgress)
                        }
                        .padding(.bottom, 14)

                        // MARK: Score text — below the ring
                        VStack(spacing: 2) {
                            Text(percentText)
                                .font(.system(size: scoreFontSize, weight: .ultraLight, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(scoreColor)

                            Text("aligned")
                                .font(.system(size: 10, weight: .light))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.40))
                        }
                        .opacity(phase1 ? 1 : 0)
                        .animation(.easeOut(duration: 0.4).delay(0.5), value: phase1)
                        .padding(.bottom, 32)

                        // MARK: Headline + detail
                        VStack(spacing: 12) {
                            Text(insight.headline)
                                .font(.system(size: headlineSize, weight: .light, design: .serif))
                                .foregroundColor(.white.opacity(0.92))
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .padding(.horizontal, 28)

                            Text(insight.detail)
                                .font(.callout)
                                .fontWeight(.light)
                                .foregroundColor(.white.opacity(0.52))
                                .multilineTextAlignment(.center)
                                .lineSpacing(5.5)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 32)
                        }
                        .opacity(phase1 ? 1 : 0)
                        .offset(y: phase1 ? 0 : 18)
                        .animation(.spring(response: 0.55, dampingFraction: 0.82).delay(0.08), value: phase1)
                        .padding(.bottom, 28)

                        // MARK: Suggestion card — only when score < 80%
                        if let suggestion = insight.suggestion {
                            SuggestionCard(text: suggestion, accentColor: scoreColor)
                                .opacity(phase2 ? 1 : 0)
                                .offset(y: phase2 ? 0 : 12)
                                .animation(.spring(response: 0.50, dampingFraction: 0.82).delay(0.06), value: phase2)
                                .padding(.horizontal, 22)
                                .padding(.bottom, 28)
                        }

                        fadeDivider
                            .opacity(phase2 ? 1 : 0)
                            .padding(.bottom, 24)

                        // MARK: Score stats
                        HStack(spacing: 0) {
                            ScoreStat(
                                value: "\(alignedCount)",
                                label: "High\nAlignment",
                                color: Color(red: 0.22, green: 0.88, blue: 0.66)
                            )
                            Rectangle()
                                .fill(Color.white.opacity(0.07))
                                .frame(width: 0.75, height: 44)
                            ScoreStat(
                                value: "\(totalScenarios - alignedCount)",
                                label: "Could\nImprove",
                                color: Color(red: 0.95, green: 0.68, blue: 0.35)
                            )
                            Rectangle()
                                .fill(Color.white.opacity(0.07))
                                .frame(width: 0.75, height: 44)
                            ScoreStat(
                                value: "\(totalScenarios)",
                                label: "Total\nScenarios",
                                color: .white.opacity(0.45)
                            )
                        }
                        .opacity(phase2 ? 1 : 0)
                        .animation(.easeOut(duration: 0.45).delay(0.10), value: phase2)
                        .padding(.bottom, 24)

                        fadeDivider
                            .opacity(phase2 ? 1 : 0)
                            .padding(.bottom, 28)

                        // MARK: Pattern badge — driven by badgePattern (aligned to score)
                        PatternBadge(pattern: badgePattern, accentColor: scoreColor)
                            .opacity(phase3 ? 1 : 0)
                            .offset(y: phase3 ? 0 : 10)
                            .animation(.spring(response: 0.50, dampingFraction: 0.82).delay(0.08), value: phase3)
                            .padding(.horizontal, 22)
                            .padding(.bottom, 36)

                        // MARK: Practice Again
                        Button(action: {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            restartPractice = true
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 13, weight: .medium))
                                Text("Practice Again")
                                    .font(.body)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.12))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.62, green: 0.76, blue: 1.00),
                                                 Color(red: 0.40, green: 0.56, blue: 0.96)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    ))
                            )
                            .shadow(
                                color: Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.32),
                                radius: 14, x: 0, y: 5
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.horizontal, 26)
                        .padding(.bottom, 52)
                        .opacity(phase4 ? 1 : 0)
                        .offset(y: phase4 ? 0 : 10)
                        .animation(.spring(response: 0.50, dampingFraction: 0.82).delay(0.08), value: phase4)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .dynamicTypeSize(.xSmall ... .accessibility1)
        .onAppear {
            engine.transition(to: auraState)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { auraVisible  = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { ringProgress = CGFloat(ratio) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) { phase1       = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.78) { phase2       = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.02) { phase3       = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.20) { phase4       = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }

    var fadeDivider: some View {
        Rectangle()
            .fill(LinearGradient(
                colors: [Color.clear, Color.white.opacity(0.07), Color.clear],
                startPoint: .leading, endPoint: .trailing
            ))
            .frame(height: 0.75)
            .padding(.horizontal, 36)
    }

    var backgroundLayer: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08).ignoresSafeArea()
            RadialGradient(
                colors: [scoreColor.opacity(0.09), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.18),
                startRadius: 10, endRadius: 360
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.0), value: scoreColor.description)
        }
    }
}

// MARK: - Suggestion Card

struct SuggestionCard: View {
    let text       : String
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(accentColor.opacity(0.75))
                Text("TRY THIS NEXT TIME")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(2.5)
                    .foregroundColor(accentColor.opacity(0.60))
            }

            Text(text)
                .font(.footnote)
                .fontWeight(.light)
                .fontDesign(.serif)
                .foregroundColor(.white.opacity(0.72))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(accentColor.opacity(0.07))
                .overlay(
                    HStack {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(LinearGradient(
                                colors: [accentColor.opacity(0.65), accentColor.opacity(0.15)],
                                startPoint: .top, endPoint: .bottom
                            ))
                            .frame(width: 3)
                            .padding(.vertical, 12)
                        Spacer()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(accentColor.opacity(0.20), lineWidth: 1)
                )
        )
    }
}

// MARK: - Score Stat

struct ScoreStat: View {
    let value: String
    let label: String
    let color: Color
    @ScaledMetric(relativeTo: .largeTitle) private var valueFontSize: CGFloat = 30

    var body: some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.system(size: valueFontSize, weight: .ultraLight, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .light))
                .tracking(0.5)
                .foregroundColor(.white.opacity(0.38))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pattern Badge

struct PatternBadge: View {
    let pattern    : ResponsePattern
    let accentColor: Color
    @ScaledMetric(relativeTo: .headline) private var nameFontSize: CGFloat = 19

    private var label: String {
        switch pattern {
        case .fixing:      return "Solution-Oriented"
        case .normalizing: return "The Normalizer"
        case .validating:  return "Attuned Listener"
        case .dismissing:  return "The Redirector"
        case .distracting: return "The Distractor"
        }
    }

    // Badge description tied to score context
    // When score < 60%, this badge = blind spot; description reflects growth
    // When score ≥ 60%, this badge = strength; description is affirming
    private var description: String {
        switch pattern {
        case .fixing:      return "You moved toward solutions before the feeling had room. Redirect that instinct toward curiosity."
        case .normalizing: return "You softened the weight of what they were carrying. The next step is sitting with it instead."
        case .validating:  return "You create space naturally — without fixing, advising, or rushing. That's the hardest skill."
        case .dismissing:  return "You moved past the feeling before it had room. The discomfort of staying is where the practice is."
        case .distracting: return "You reached for relief over presence. Staying one beat longer — consistently — is the shift."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 7) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(accentColor.opacity(0.65))
                Text("YOUR DOMINANT PATTERN")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.5)
                    .foregroundColor(.white.opacity(0.38))
            }

            Text(label)
                .font(.system(size: nameFontSize, weight: .regular, design: .serif))
                .foregroundColor(.white.opacity(0.88))

            Rectangle()
                .fill(accentColor.opacity(0.20))
                .frame(height: 0.75)

            Text(description)
                .font(.footnote)
                .fontWeight(.light)
                .foregroundColor(.white.opacity(0.50))
                .lineSpacing(4.5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(0.07), Color.clear],
                        startPoint: .top, endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(accentColor.opacity(0.16), lineWidth: 1)
                )
        )
        .shadow(color: accentColor.opacity(0.08), radius: 12, x: 0, y: 5)
    }
}

#Preview {
    NavigationStack {
        ReflectionView(
            totalScenarios     : 10,
            alignedCount       : 5,
            dominantPattern    : .validating,
            dominantMissed     : .fixing,
            patternCounts      : [.validating: 5, .fixing: 3, .dismissing: 2],
            missedPatternCounts: [.fixing: 3, .dismissing: 2]
        )
    }
}

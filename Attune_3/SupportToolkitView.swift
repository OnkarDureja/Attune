//
//  SupportToolkitView.swift
//  Attune_3
//

import SwiftUI

// MARK: - Data Models (unchanged)

struct Technique: Identifiable {
    let id    = UUID()
    let step  : String
    let title : String
    let body  : String
    let tip   : String?
}

struct SupportPhrase: Identifiable {
    let id   = UUID()
    let say  : String
    let avoid: String
    let why  : String
}

// MARK: - Content (unchanged)

private let groundingTechniques: [Technique] = [
    Technique(
        step: "01", title: "5 · 4 · 3 · 2 · 1 Grounding",
        body: "Guide them to notice: 5 things they can see, 4 they can touch, 3 they can hear, 2 they can smell, 1 they can taste. Say it slowly with them — your calm voice matters more than the exercise.",
        tip: "Don't rush. Each sense takes 10–15 seconds. Your pace sets their pace."
    ),
    Technique(
        step: "02", title: "Orienting to the Room",
        body: "Ask them to look around and name 3 objects they can physically see. Then ask: \"What color is the floor?\" or \"Can you feel your feet on the ground?\"\n\nThis anchors them back into physical space — pulling them out of their internal spiral.",
        tip: "Specific, concrete questions work better than open-ended ones during a panic episode."
    ),
    Technique(
        step: "03", title: "Body Scan — Feet First",
        body: "Ask them to press both feet flat on the ground and feel the pressure. Then move attention upward: legs, back, hands. Name each part with them.\n\nPhysical sensation interrupts the anxiety loop in the nervous system.",
        tip: "Keep your voice low and steady. Avoid high-pitched reassurance — it signals threat, not safety."
    ),
    Technique(
        step: "04", title: "Safe Place Visualization",
        body: "Gently ask them to close their eyes and picture a place where they've felt completely safe — could be a room, a beach, anywhere.\n\nAsk: \"What does it smell like there? What do you hear?\"\n\nThis activates the parasympathetic nervous system — the body's natural calm response.",
        tip: "Only try this once they're slightly calmer. Doesn't work mid-peak panic."
    ),
]

private let breathingTechniques: [Technique] = [
    Technique(
        step: "01", title: "4 · 4 · 6 Breathing",
        body: "Breathe in for 4 counts, hold for 4, breathe out for 6. Do it with them — don't just instruct.\n\nThe extended exhale activates the vagus nerve, slowing heart rate within 60–90 seconds.",
        tip: "Say \"breathe with me\" not \"you need to breathe.\" Doing it together removes pressure."
    ),
    Technique(
        step: "02", title: "Box Breathing",
        body: "In for 4 · Hold for 4 · Out for 4 · Hold for 4.\n\nRepeat 4 times. Used by emergency responders and athletes under pressure. Equalizing all four phases creates rapid nervous system balance.",
        tip: "Trace a square with your finger as you count — give them something to follow visually."
    ),
    Technique(
        step: "03", title: "Physiological Sigh",
        body: "Ask them to take a deep breath in, then at the top — sniff in a little more air to fully inflate the lungs. Then a long, slow exhale through the mouth.\n\nThis is the fastest scientifically-backed method to reduce acute stress. One or two sighs can reset the nervous system.",
        tip: "This works even if they can't maintain a full breathing pattern. Single sigh, big impact."
    ),
    Technique(
        step: "04", title: "Breathe With Them — Physically",
        body: "Place a hand on your own chest and breathe visibly. Exaggerate slightly so they can see your chest rise.\n\nHumans are neurologically wired to mirror breathing. Your regulated breathing becomes their template — this is called co-regulation.",
        tip: "This works even in silence. You don't have to say anything."
    ),
]

private let supportPhrases: [SupportPhrase] = [
    SupportPhrase(
        say:   "\"I'm here. You're not alone right now.\"",
        avoid: "\"Calm down.\" / \"Relax.\"",
        why:   "Telling someone to calm down implies they're doing something wrong. Presence — not instruction — is what the nervous system needs."
    ),
    SupportPhrase(
        say:   "\"This will pass. Your body is trying to protect you.\"",
        avoid: "\"There's nothing to worry about.\"",
        why:   "Dismissing the threat invalidates their experience. Naming what's happening physiologically reduces fear of the fear itself."
    ),
    SupportPhrase(
        say:   "\"Can you feel your feet on the floor?\"",
        avoid: "\"Think positive.\" / \"It's all in your head.\"",
        why:   "Anxiety lives in abstraction. Physical sensation interrupts the mental loop — \"in your head\" reinforces shame."
    ),
    SupportPhrase(
        say:   "\"Do you want me to stay close, or give you space?\"",
        avoid: "\"You're having a panic attack.\" (unless they ask)",
        why:   "Labeling the episode can sometimes escalate it. Asking about space gives them agency — a key factor in reducing panic."
    ),
    SupportPhrase(
        say:   "\"You don't have to explain anything right now.\"",
        avoid: "\"Why are you feeling this way?\"",
        why:   "\"Why\" questions require reasoning — the prefrontal cortex is offline during acute anxiety. Remove the pressure to explain."
    ),
    SupportPhrase(
        say:   "\"Take your time. I'm not going anywhere.\"",
        avoid: "\"Others have it worse.\" / \"You should be grateful.\"",
        why:   "Comparison creates shame on top of anxiety. Unconditional presence without time pressure is the most powerful signal of safety."
    ),
]

private let approachSteps: [Technique] = [
    Technique(
        step: "01", title: "Approach Calmly",
        body: "Lower your own energy first. Slow your movement, soften your face, drop your shoulders.\n\nYour nervous system is contagious — if you're anxious or rushed, it will amplify theirs. Regulated presence is your primary tool.",
        tip: "Sit or crouch to their level if possible. Height difference can feel threatening."
    ),
    Technique(
        step: "02", title: "Ask Before Touching",
        body: "Never touch someone during a panic attack without asking first — even a hand on the shoulder.\n\nSay: \"Is it okay if I sit next to you?\" or \"Can I hold your hand?\"\n\nTouch without consent can intensify the response, especially if trauma is involved.",
        tip: "If they say no — that's okay. Your presence still matters."
    ),
    Technique(
        step: "03", title: "Don't Problem-Solve",
        body: "During the episode, there is no problem to solve. The job is to regulate — not explain, not fix, not advise.\n\nAfter they've calmed (20–30 minutes later), you can gently check in about what they need long-term.",
        tip: "\"What can I do?\" is better than assuming. Ask. Then listen."
    ),
    Technique(
        step: "04", title: "Stay Until They're Stable",
        body: "Don't rush to leave once the peak passes. The 10–15 minutes after are when people feel most embarrassed and alone.\n\nSit quietly with them. You don't have to talk. Normalize the experience without dramatizing it.",
        tip: "\"This happens to a lot of people. You did nothing wrong.\" — simple, true, helpful."
    ),
    Technique(
        step: "05", title: "After — Check In Later",
        body: "Send a message that evening or the next day. Not to analyze, just to say you're thinking of them.\n\nThis signals that you saw them — fully, without judgment — and you're still there. That continuity is healing.",
        tip: "Keep it brief. \"Thinking of you. No need to reply.\" is enough."
    ),
]

// MARK: - Tab Definition

private struct TabItem {
    let label  : String
    let icon   : String
    let accent : Color
}

private let tabs: [TabItem] = [
    TabItem(label: "Approach",   icon: "figure.walk",  accent: Color(red: 0.95, green: 0.72, blue: 0.32)),
    TabItem(label: "What to Say",icon: "bubble.left",  accent: Color(red: 0.75, green: 0.55, blue: 1.00)),
    TabItem(label: "Breathe",    icon: "wind",         accent: Color(red: 0.38, green: 0.60, blue: 1.00)),
    TabItem(label: "Ground",     icon: "leaf",         accent: Color(red: 0.24, green: 0.78, blue: 0.60)),
]

// MARK: - Main View

struct SupportToolkitView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    @State private var appeared    = false

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08).ignoresSafeArea()
            RadialGradient(
                colors: [
                    tabs[selectedTab].accent.opacity(0.12),
                    Color.clear
                ],
                center: UnitPoint(x: 0.5, y: 0.1),
                startRadius: 0,
                endRadius: 360
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.7), value: selectedTab)

            VStack(spacing: 0) {

                // MARK: Nav bar
                HStack(alignment: .center) {
                    Button(action: { dismiss() }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.06))
                                .frame(width: 36, height: 36)
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .light))
                                .foregroundColor(.white.opacity(0.60))  // raised from 0.55
                        }
                    }

                    Spacer()

                    VStack(spacing: 3) {                                // spacing increased for breathing room
                        // All-caps nav supertitle — size raised 9→10, tracking reduced 4→3.5
                        Text("IN THE MOMENT")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(3.5)
                            .foregroundColor(.white.opacity(0.38))      // raised from 0.28

                        // Subtitle — .caption (12pt) semantic, opacity raised from 0.18 → 0.42
                        // 0.18 was a critical contrast failure on dark bg
                        Text("Supporting others")
                            .font(.caption)
                            .fontWeight(.light)
                            .foregroundColor(.white.opacity(0.42))      // critical fix: 0.18 → 0.42
                    }

                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)

                // MARK: Tab bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                            TabPill(
                                tab     : tab,
                                selected: selectedTab == index,
                                onTap   : {
                                    withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) {
                                        selectedTab = index
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                }
                .padding(.bottom, 16)

                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 1)
                        .fill(tabs[selectedTab].accent.opacity(0.45))
                        .frame(width: 32, height: 1.5)
                        .animation(.spring(response: 0.42, dampingFraction: 0.80), value: selectedTab)
                    Spacer()
                }
                .padding(.bottom, 20)

                // MARK: Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        switch selectedTab {
                        case 0:
                            SectionView(
                                eyebrow    : "APPROACH",
                                title      : "The first 30 seconds\nset the tone.",
                                description: "What you do when you first arrive matters more than what you say. These steps apply to panic attacks, anxiety spirals, and emotional shutdown.",
                                accent     : tabs[0].accent,
                                content    : {
                                    AnyView(TechniqueStack(techniques: approachSteps, accent: tabs[0].accent))
                                }
                            )

                        case 1:
                            SectionView(
                                eyebrow    : "LANGUAGE",
                                title      : "Words carry\nphysiological weight.",
                                description: "The right phrase reduces cortisol. The wrong one escalates panic. These are evidence-backed, not just kind.",
                                accent     : tabs[1].accent,
                                content    : {
                                    AnyView(PhraseStack(phrases: supportPhrases, accent: tabs[1].accent))
                                }
                            )

                        case 2:
                            SectionView(
                                eyebrow    : "BREATHING",
                                title      : "Regulate\nthe nervous system.",
                                description: "Pick a technique and breathe together. Co-regulation — doing it alongside them — works faster than instruction alone.",
                                accent     : tabs[2].accent,
                                content    : {
                                    AnyView(
                                        VStack(spacing: 10) {
                                            ForEach(BreathSession.all) { session in
                                                BreathSessionCard(session: session, accent: tabs[2].accent)
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.top, 4)
                                        .padding(.bottom, 16)
                                    )
                                }
                            )

                        case 3:
                            SectionView(
                                eyebrow    : "GROUNDING",
                                title      : "Bring them\nback to now.",
                                description: "Use these when someone is overwhelmed or losing touch with the present. Guide them slowly — your calm voice is part of the technique.",
                                accent     : tabs[3].accent,
                                content    : {
                                    AnyView(TechniqueStack(techniques: groundingTechniques, accent: tabs[3].accent))
                                }
                            )

                        default:
                            EmptyView()
                        }
                    }
                    .padding(.bottom, 48)
                }
                .id(selectedTab)
            }
        }
        .navigationBarHidden(true)
        .dynamicTypeSize(.xSmall ... .accessibility2)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { appeared = true }
        }
    }
}

// MARK: - Tab Pill

fileprivate struct TabPill: View {
    let tab     : TabItem
    let selected: Bool
    let onTap   : () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                // Symbol weight matches adjacent text weight for visual harmony
                Image(systemName: tab.icon)
                    .font(.system(size: 11, weight: selected ? .medium : .light))
                    .foregroundColor(selected ? tab.accent : .white.opacity(0.42))  // raised from 0.35
                // .subheadline (15pt) → too large for a pill; using .footnote (13pt) semantic
                Text(tab.label)
                    .font(.footnote)
                    .fontWeight(selected ? .medium : .light)
                    .foregroundColor(selected ? .white.opacity(0.92) : .white.opacity(0.42))  // raised from 0.35
                    // No custom tracking — SF manages its own tracking at 13pt
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(selected
                          ? tab.accent.opacity(0.14)
                          : Color.white.opacity(0.05))
                    .overlay(
                        Capsule()
                            .strokeBorder(
                                selected ? tab.accent.opacity(0.30) : Color.white.opacity(0.06),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.38, dampingFraction: 0.78), value: selected)
    }
}

// MARK: - Section View

struct SectionView<Content: View>: View {
    let eyebrow    : String
    let title      : String
    let description: String
    let accent     : Color
    let content    : () -> Content

    // Scaled display heading — relative to .title
    @ScaledMetric(relativeTo: .title) private var titleFontSize: CGFloat = 28

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            VStack(alignment: .leading, spacing: 10) {
                // Eyebrow — all-caps section label; size raised 9→10
                Text(eyebrow)
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(3.5)                                      // reduced from 4
                    .foregroundColor(accent.opacity(0.80))              // raised from 0.70

                // Title — New York serif at scaled display size
                Text(title)
                    .font(.system(size: titleFontSize, weight: .light, design: .serif))
                    .foregroundColor(.white.opacity(0.90))
                    .lineSpacing(5)
                    // No custom tracking — system manages optical tracking at display sizes

                // Description — .callout (16pt) semantic body text
                Text(description)
                    .font(.callout)
                    .fontWeight(.light)
                    .foregroundColor(.white.opacity(0.48))              // raised from 0.40
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)

            content()
        }
        .padding(.top, 4)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}

// MARK: - Technique Stack

struct TechniqueStack: View {
    let techniques: [Technique]
    let accent    : Color

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(techniques.enumerated()), id: \.element.id) { index, technique in
                TechniqueCard(
                    technique: technique,
                    accent   : accent,
                    isLast   : index == techniques.count - 1
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(.horizontal, 18)
    }
}

// MARK: - Technique Card

struct TechniqueCard: View {
    let technique: Technique
    let accent   : Color
    let isLast   : Bool
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Header
            Button(action: {
                withAnimation(.spring(response: 0.44, dampingFraction: 0.82)) {
                    expanded.toggle()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }) {
                HStack(alignment: .center, spacing: 16) {

                    // Step number — monospaced, editorial
                    Text(technique.step)
                        .font(.system(size: 13, weight: .ultraLight, design: .monospaced))
                        .foregroundColor(accent.opacity(expanded ? 0.90 : 0.50))  // raised from 0.45
                        .frame(width: 24, alignment: .center)
                        .animation(.easeInOut(duration: 0.25), value: expanded)

                    // Technique title — .callout (16pt) semantic, appropriate for list item titles
                    Text(technique.title)
                        .font(.callout)
                        .fontWeight(.regular)
                        .foregroundColor(.white.opacity(expanded ? 0.95 : 0.82))  // raised from 0.78
                        .multilineTextAlignment(.leading)
                        .animation(.easeInOut(duration: 0.25), value: expanded)

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(expanded ? accent.opacity(0.15) : Color.white.opacity(0.05))
                            .frame(width: 26, height: 26)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .light))
                            .foregroundColor(expanded ? accent.opacity(0.85) : .white.opacity(0.35))  // raised from 0.25
                            .rotationEffect(.degrees(expanded ? 180 : 0))
                    }
                    .animation(.spring(response: 0.38, dampingFraction: 0.75), value: expanded)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 17)
            }
            .buttonStyle(PlainButtonStyle())

            // Expanded body
            if expanded {
                VStack(alignment: .leading, spacing: 16) {

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.35), Color.white.opacity(0.06)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 0.75)
                        .padding(.horizontal, 18)

                    // Body text — .callout (16pt) semantic, .light weight for reading comfort
                    Text(technique.body)
                        .font(.callout)
                        .fontWeight(.light)
                        .foregroundColor(.white.opacity(0.65))          // raised from 0.60
                        .lineSpacing(5)
                        .padding(.horizontal, 58)

                    // Tip — New York serif italic for tonal distinction; .footnote (13pt)
                    if let tip = technique.tip {
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(accent.opacity(0.60))
                                .frame(width: 4, height: 4)
                                .padding(.top, 5)

                            Text(tip)
                                .font(.footnote)
                                .fontWeight(.light)
                                .italic()
                                // design: .serif not available directly on .footnote modifier;
                                // using system with design parameter
                                .font(.system(.footnote, design: .serif))
                                .foregroundColor(accent.opacity(0.85))  // raised from 0.80
                                .lineSpacing(4.5)
                        }
                        .padding(.horizontal, 58)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(accent.opacity(0.06))
                                .padding(.horizontal, 50)
                        )
                    }
                }
                .padding(.bottom, 18)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(expanded ? 0.09 : 0.05),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                )
                .overlay(
                    HStack {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        accent.opacity(expanded ? 0.65 : 0.0),
                                        accent.opacity(expanded ? 0.15 : 0.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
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
                            expanded ? accent.opacity(0.22) : Color.white.opacity(0.07),
                            lineWidth: expanded ? 1.2 : 0.8
                        )
                        .animation(.easeInOut(duration: 0.25), value: expanded)
                )
        )
        .shadow(
            color: expanded ? accent.opacity(0.10) : Color.black.opacity(0.12),
            radius: expanded ? 16 : 8,
            x: 0, y: expanded ? 6 : 3
        )
        .animation(.spring(response: 0.44, dampingFraction: 0.82), value: expanded)
    }
}

// MARK: - Breathing Link Card

struct BreathingLinkCard: View {
    let accent: Color

    var body: some View {
        NavigationLink(destination: BreathingView()) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.12))
                        .frame(width: 38, height: 38)
                    // Symbol weight .light — matches secondary text weight
                    Image(systemName: "lungs.fill")
                        .font(.system(size: 15, weight: .light))
                        .foregroundColor(accent.opacity(0.80))
                }

                VStack(alignment: .leading, spacing: 2) {
                    // .subheadline (15pt) semantic for card title
                    Text("Guided Breathing")
                        .font(.subheadline)
                        .fontWeight(.regular)
                        .foregroundColor(.white.opacity(0.85))          // raised from 0.82

                    // .caption (12pt) semantic for subtitle — scales with DT
                    Text("Follow along together, live")
                        .font(.caption)
                        .fontWeight(.light)
                        .foregroundColor(.white.opacity(0.42))          // raised from 0.32
                }

                Spacer()

                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .light))
                    .foregroundColor(accent.opacity(0.60))              // raised from 0.55
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(accent.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(accent.opacity(0.20), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 18)
            .padding(.top, 10)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Phrase Stack

struct PhraseStack: View {
    let phrases: [SupportPhrase]
    let accent : Color

    var body: some View {
        VStack(spacing: 10) {
            ForEach(phrases) { phrase in
                PhraseCard(phrase: phrase, accent: accent)
            }
        }
        .padding(.horizontal, 18)
    }
}

// MARK: - Phrase Card

struct PhraseCard: View {
    let phrase : SupportPhrase
    let accent : Color
    @State private var expanded = false

    private let sayColor   = Color(red: 0.24, green: 0.78, blue: 0.58)
    private let avoidColor = Color(red: 0.92, green: 0.38, blue: 0.35)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            Button(action: {
                withAnimation(.spring(response: 0.44, dampingFraction: 0.82)) {
                    expanded.toggle()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }) {
                VStack(alignment: .leading, spacing: 14) {

                    // SAY row
                    HStack(alignment: .top, spacing: 10) {
                        // Badge label — size raised 8→9, tracking 2.5→2
                        Text("SAY")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(2)
                            .foregroundColor(sayColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(sayColor.opacity(0.12))
                                    .overlay(
                                        Capsule().strokeBorder(sayColor.opacity(0.25), lineWidth: 0.8)
                                    )
                            )
                            .padding(.top, 1)

                        // Say quote — New York serif for human voice quality; .callout (16pt)
                        Text(phrase.say)
                            .font(.callout)
                            .fontWeight(.regular)
                            .fontDesign(.serif)                         // .fontDesign available iOS 16.1+
                            .foregroundColor(.white.opacity(0.88))      // raised from 0.86
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)
                    }

                    Rectangle()
                        .fill(Color.white.opacity(0.05))
                        .frame(height: 0.75)

                    // AVOID row
                    HStack(alignment: .top, spacing: 10) {
                        // Badge label — size raised 8→9, tracking 2.5→2
                        Text("NOT")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(2)
                            .foregroundColor(avoidColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(avoidColor.opacity(0.10))
                                    .overlay(
                                        Capsule().strokeBorder(avoidColor.opacity(0.22), lineWidth: 0.8)
                                    )
                            )
                            .padding(.top, 1)

                        // Avoid text — .footnote (13pt) semantic; .light weight for de-emphasis
                        Text(phrase.avoid)
                            .font(.footnote)
                            .fontWeight(.light)
                            .foregroundColor(.white.opacity(0.42))      // raised from 0.38
                            .strikethrough(true, color: avoidColor.opacity(0.30))
                            .lineSpacing(3)
                            .multilineTextAlignment(.leading)
                    }

                    // "Why this matters" toggle
                    HStack {
                        Spacer()
                        HStack(spacing: 5) {
                            // .caption (12pt) semantic — minimum for interactive affordance label
                            Text(expanded ? "Close" : "Why this matters")
                                .font(.caption)
                                .fontWeight(.light)
                                .foregroundColor(accent.opacity(expanded ? 0.60 : 0.45))  // raised from 0.55/0.38
                            Image(systemName: "chevron.down")
                                .font(.system(size: 9, weight: .light))
                                .foregroundColor(accent.opacity(0.40))  // raised from 0.35
                                .rotationEffect(.degrees(expanded ? 180 : 0))
                                .animation(.spring(response: 0.35, dampingFraction: 0.75), value: expanded)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 18)
            }
            .buttonStyle(PlainButtonStyle())

            // Expanded why text
            if expanded {
                VStack(alignment: .leading, spacing: 0) {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.40), Color.white.opacity(0.05)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 0.75)
                        .padding(.horizontal, 18)

                    HStack(alignment: .top, spacing: 14) {
                        Rectangle()
                            .fill(accent.opacity(0.45))
                            .frame(width: 2)
                            .cornerRadius(1)
                            .padding(.vertical, 2)

                        // Why explanation — .footnote (13pt) semantic, .light weight
                        Text(phrase.why)
                            .font(.footnote)
                            .fontWeight(.light)
                            .foregroundColor(.white.opacity(0.60))      // raised from 0.55
                            .lineSpacing(5.5)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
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
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(
                            expanded ? accent.opacity(0.20) : Color.white.opacity(0.07),
                            lineWidth: expanded ? 1.2 : 0.8
                        )
                        .animation(.easeInOut(duration: 0.25), value: expanded)
                )
        )
        .shadow(
            color: expanded ? accent.opacity(0.08) : Color.black.opacity(0.10),
            radius: expanded ? 14 : 7,
            x: 0, y: expanded ? 5 : 3
        )
        .animation(.spring(response: 0.44, dampingFraction: 0.82), value: expanded)
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    NavigationStack { SupportToolkitView() }
}

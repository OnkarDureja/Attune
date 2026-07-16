//
//  PracticeView.swift
//  Attune_3
//

import SwiftUI

struct PracticeView: View {
    @StateObject private var engine = AuraEngine()
    @Environment(\.dismiss) private var dismiss

    private let scenarios = ScenarioModel.all

    @State private var currentIndex      = 0
    @State private var selectedResponse  : Response? = nil
    @State private var showFeedback      = false
    @State private var correctCount      = 0
    @State private var navigateToReflect = false
    @State private var scenarioOpacity   : Double  = 1.0
    @State private var feedbackOffset    : CGFloat = 20
    @State private var isPausing         = false
    @State private var promptOpacity     : Double  = 1.0
    @State private var showSoftenedText  = false
    @State private var patternCounts     : [ResponsePattern: Int] = [:]  // all choices
    @State private var missedPatternCounts: [ResponsePattern: Int] = [:] // only low + medium
    @State private var showExitAlert     = false

    @ScaledMetric(relativeTo: .title2) private var promptFontSize: CGFloat = 23

    private var scenario: Scenario { scenarios[currentIndex] }
    private var isIntensiveScenario: Bool { currentIndex == Scenario.intensiveIndex }
    private var hasStarted: Bool { currentIndex > 0 || selectedResponse != nil }

    private var currentStability: Double {
        let total = currentIndex + 1
        return total > 0 ? Double(correctCount) / Double(total) : 1.0
    }

    // Dominant across ALL choices (used when score is high — reflects genuine style)
    private var dominantPattern: ResponsePattern {
        patternCounts.max(by: { $0.value < $1.value })?.key ?? .validating
    }

    // Dominant across MISSED choices only (used when score is low — reflects actual blind spot)
    private var dominantMissedPattern: ResponsePattern {
        missedPatternCounts.max(by: { $0.value < $1.value })?.key ?? dominantPattern
    }

    var body: some View {
        ZStack {
            backgroundLayer

            NavigationLink(
                destination: ReflectionView(
                    totalScenarios     : scenarios.count,
                    alignedCount       : correctCount,
                    dominantPattern    : dominantPattern,
                    dominantMissed     : dominantMissedPattern,
                    patternCounts      : patternCounts,
                    missedPatternCounts: missedPatternCounts,
                    onGoHome           : { dismiss() }   // pop PracticeView when ReflectionView goes home
                ),
                isActive: $navigateToReflect
            ) { EmptyView() }

            VStack(alignment: .leading, spacing: 0) {

                // MARK: Nav bar
                HStack {
                    Button(action: {
                        if hasStarted { showExitAlert = true } else { dismiss() }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.06))
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.50))
                        }
                    }

                    Spacer()

                    HStack(spacing: 5) {
                        ForEach(0..<scenarios.count, id: \.self) { i in
                            Capsule()
                                .fill(
                                    i < currentIndex
                                    ? Color.white.opacity(0.40)
                                    : i == currentIndex
                                      ? Color.white.opacity(0.85)
                                      : Color.white.opacity(0.14)
                                )
                                .frame(width: i == currentIndex ? 18 : 5, height: 5)
                                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: currentIndex)
                        }
                    }

                    Spacer()

                    Text("\(currentIndex + 1) / \(scenarios.count)")
                        .font(.system(size: 11, weight: .light, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(.white.opacity(0.40))
                        .frame(width: 36, alignment: .trailing)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // MARK: Aura
                AuraView(engine: engine, size: 126)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 14)
                    .padding(.bottom, 14)

                // MARK: Scenario content
                VStack(alignment: .leading, spacing: 0) {

                    Text("SCENARIO \(currentIndex + 1)")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(3)
                        .foregroundColor(.white.opacity(0.38))
                        .padding(.horizontal, 28)
                        .padding(.bottom, 6)

                    Text(scenario.speaker)
                        .font(.caption)
                        .fontWeight(.regular)
                        .foregroundColor(.white.opacity(0.42))
                        .padding(.horizontal, 28)
                        .padding(.bottom, 10)

                    Group {
                        if showSoftenedText {
                            Text("…okay.")
                                .font(.system(size: promptFontSize, weight: .light, design: .serif))
                                .foregroundColor(.white.opacity(0.35))
                        } else {
                            Text(scenario.prompt)
                                .font(.system(size: promptFontSize, weight: .light, design: .serif))
                                .foregroundColor(.white.opacity(0.90))
                                .lineSpacing(5)
                        }
                    }
                    .padding(.horizontal, 28)
                    .opacity(promptOpacity)
                    .animation(.easeInOut(duration: 0.4), value: promptOpacity)
                }
                .padding(.bottom, 22)
                .opacity(scenarioOpacity)

                // MARK: Responses / Feedback
                if showFeedback, let selected = selectedResponse {
                    feedbackView(for: selected)
                        .offset(y: feedbackOffset)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .padding(.horizontal, 20)
                } else {
                    responseCards
                        .opacity(scenarioOpacity)
                        .opacity(isPausing ? 0.35 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: isPausing)
                }

                Spacer(minLength: 12)
            }
        }
        .navigationBarHidden(true)
        .dynamicTypeSize(.xSmall ... .accessibility1)
        .onAppear { engine.transition(to: .calm) }
        .alert("End Session?", isPresented: $showExitAlert) {
            Button("End Session", role: .destructive) { dismiss() }
            Button("Keep Going", role: .cancel) { }
        } message: {
            Text("Your progress will be lost. You'll start from the beginning next time.")
        }
    }

    // MARK: - Response Cards

    var responseCards: some View {
        let labels = ["A", "B", "C", "D"]
        return VStack(spacing: 9) {
            ForEach(Array(scenario.responses.enumerated()), id: \.element.id) { index, response in
                ResponseCard(
                    label     : index < labels.count ? labels[index] : "—",
                    response  : response,
                    isSelected: selectedResponse?.id == response.id,
                    isDimmed  : selectedResponse != nil && selectedResponse?.id != response.id,
                    auraColor : engine.state.primaryColor,
                    onTap     : { handleSelection(response) }
                )
                .disabled(isPausing)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Feedback View

    func feedbackView(for response: Response) -> some View {
        VStack(alignment: .leading, spacing: 18) {

            HStack(spacing: 10) {
                Circle()
                    .fill(alignmentColor(for: response.alignmentLevel))
                    .frame(width: 7, height: 7)
                    .shadow(color: alignmentColor(for: response.alignmentLevel).opacity(0.8), radius: 5)

                Text(response.alignmentLevel.label.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(2.5)
                    .foregroundColor(alignmentColor(for: response.alignmentLevel))

                Spacer()
            }

            AlignmentBar(level: response.alignmentLevel)
                .frame(height: 3)

            Text(response.explanation)
                .font(.callout)
                .fontWeight(.light)
                .foregroundColor(.white.opacity(0.65))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: advance) {
                HStack(spacing: 8) {
                    Text(currentIndex < scenarios.count - 1 ? "Next" : "See Reflection")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Image(systemName: currentIndex < scenarios.count - 1 ? "arrow.right" : "checkmark")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.12))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(
                            colors: [Color(red: 0.62, green: 0.76, blue: 1.00),
                                     Color(red: 0.40, green: 0.56, blue: 0.96)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                )
                .shadow(color: Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.30), radius: 10, x: 0, y: 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(0.07), Color.clear],
                        startPoint: .top, endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 0.8)
                )
        )
        .shadow(color: .black.opacity(0.16), radius: 14, x: 0, y: 6)
    }

    // MARK: - Selection Logic

    func handleSelection(_ response: Response) {
        guard !isPausing else { return }

        // Track ALL choices
        patternCounts[response.pattern, default: 0] += 1

        // Track only non-high (missed) choices — this powers the blind-spot badge
        if response.alignmentLevel != .high {
            missedPatternCounts[response.pattern, default: 0] += 1
        }

        switch response.alignmentLevel {
        case .high:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            correctCount += 1
            engine.transition(to: .supportive)
            engine.update(stability: currentStability)
            selectedResponse = response
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                showFeedback = true; feedbackOffset = 0
            }
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            engine.transition(to: .neutral)
            engine.update(stability: currentStability)
            selectedResponse = response
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                showFeedback = true; feedbackOffset = 0
            }
        case .low:
            isPausing = true
            engine.transition(to: .invalidating)
            withAnimation(.easeInOut(duration: 0.5)) { promptOpacity = 0.50 }
            if isIntensiveScenario {
                withAnimation(.easeInOut(duration: 0.4)) { showSoftenedText = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    promptOpacity = 1.0; showSoftenedText = false
                }
                isPausing = false
                engine.update(stability: currentStability)
                selectedResponse = response
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    showFeedback = true; feedbackOffset = 0
                }
            }
        }
    }

    func advance() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if currentIndex < scenarios.count - 1 {
            withAnimation(.easeOut(duration: 0.20)) { scenarioOpacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
                currentIndex    += 1
                selectedResponse = nil
                showFeedback     = false
                feedbackOffset   = 20
                showSoftenedText = false
                engine.transition(to: .calm)
                withAnimation(.easeOut(duration: 0.45)) { scenarioOpacity = 1 }
            }
        } else {
            navigateToReflect = true
        }
    }

    func alignmentColor(for level: AlignmentLevel) -> Color {
        switch level {
        case .high:   return Color(red: 0.20, green: 0.85, blue: 0.65)
        case .medium: return Color(red: 0.90, green: 0.75, blue: 0.30)
        case .low:    return Color(red: 0.90, green: 0.35, blue: 0.35)
        }
    }

    var backgroundLayer: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08).ignoresSafeArea()
            RadialGradient(
                colors: [Color(red: 0.12, green: 0.16, blue: 0.38).opacity(0.26), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.25),
                startRadius: 40, endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Response Card

struct ResponseCard: View {
    let label    : String
    let response : Response
    let isSelected: Bool
    let isDimmed : Bool
    let auraColor: Color
    let onTap    : () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Text(label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(isSelected ? auraColor.opacity(0.90) : Color.white.opacity(0.32))
                    .frame(width: 18)
                    .animation(.easeInOut(duration: 0.22), value: isSelected)

                Text(response.text)
                    .font(.subheadline)
                    .fontWeight(.regular)
                    .foregroundColor(isDimmed ? Color.white.opacity(0.22) : Color.white.opacity(0.86))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(3.5)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(auraColor.opacity(0.80))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [Color.white.opacity(isSelected ? 0.09 : 0.04), Color.clear],
                            startPoint: .top, endPoint: .bottom
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                isSelected ? auraColor.opacity(0.40) : Color.white.opacity(0.07),
                                lineWidth: isSelected ? 1.2 : 0.8
                            )
                    )
            )
            .shadow(
                color: isSelected ? auraColor.opacity(0.10) : Color.black.opacity(0.10),
                radius: isSelected ? 12 : 6, x: 0, y: 4
            )
            .scaleEffect(isSelected ? 1.015 : (pressed ? 0.982 : 1.0))
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isDimmed || isSelected)
        .animation(.spring(response: 0.42, dampingFraction: 0.80), value: isSelected)
        .animation(.easeOut(duration: 0.25), value: isDimmed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if !isSelected && !isDimmed { pressed = true } }
                .onEnded   { _ in pressed = false }
        )
    }
}

// MARK: - Alignment Bar

struct AlignmentBar: View {
    let level: AlignmentLevel
    @State private var fill: CGFloat = 0

    var target: CGFloat {
        switch level { case .high: return 0.88; case .medium: return 0.52; case .low: return 0.18 }
    }
    var color: Color {
        switch level {
        case .high:   return Color(red: 0.20, green: 0.85, blue: 0.65)
        case .medium: return Color(red: 0.90, green: 0.75, blue: 0.30)
        case .low:    return Color(red: 0.90, green: 0.35, blue: 0.35)
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.07))
                Capsule()
                    .fill(LinearGradient(
                        colors: [color, color.opacity(0.60)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: geo.size.width * fill)
                    .shadow(color: color.opacity(0.50), radius: 4)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.85).delay(0.18)) { fill = target }
        }
    }
}

#Preview { PracticeView() }

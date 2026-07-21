//
//  PracticeView.swift
//  Attune
//

import SwiftUI
import SwiftData

struct PracticeView: View {
    @StateObject private var viewModel = PracticeViewModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            backgroundLayer

            NavigationLink(
                destination: ReflectionView(
                    totalScenarios     : viewModel.scenarios.count,
                    alignedCount       : viewModel.correctCount,
                    dominantPattern    : viewModel.dominantPattern,
                    dominantMissed     : viewModel.dominantMissedPattern,
                    patternCounts      : viewModel.patternCounts,
                    missedPatternCounts: viewModel.missedPatternCounts,
                    onGoHome           : { dismiss() }
                ),
                isActive: $viewModel.navigateToReflect
            ) { EmptyView() }

            VStack(alignment: .leading, spacing: 0) {

                // ── NAV ──────────────────────────────────────────
                HStack {
                    Button(action: {
                        if viewModel.requestClose() { dismiss() }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.06))
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.45))
                        }
                    }

                    Spacer()

                    // Progress dots
                    HStack(spacing: 5) {
                        ForEach(0..<viewModel.scenarios.count, id: \.self) { i in
                            Capsule()
                                .fill(
                                    i < viewModel.currentIndex
                                    ? Color.white.opacity(0.40)
                                    : i == viewModel.currentIndex
                                      ? Color.white.opacity(0.85)
                                      : Color.white.opacity(0.12)
                                )
                                .frame(width: i == viewModel.currentIndex ? 20 : 6, height: 5)
                                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: viewModel.currentIndex)
                        }
                    }

                    Spacer()

                    Text("\(viewModel.currentIndex + 1) / \(viewModel.scenarios.count)")
                        .font(.system(size: 11, weight: .light, design: .monospaced))
                        .foregroundColor(.white.opacity(0.25))
                        .frame(width: 36, alignment: .trailing)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // ── AURA ─────────────────────────────────────────
                AuraView(engine: viewModel.engine, size: 126)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 14)
                    .padding(.bottom, 14)

                // ── SCENARIO CONTENT ──────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    Text("SCENARIO \(viewModel.currentIndex + 1) OF \(viewModel.scenarios.count)")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(3.5)
                        .foregroundColor(.white.opacity(0.22))
                        .padding(.horizontal, 28)
                        .padding(.bottom, 6)

                    Text(viewModel.scenario.speaker)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.35))
                        .tracking(0.2)
                        .padding(.horizontal, 28)
                        .padding(.bottom, 10)

                    Group {
                        if viewModel.showSoftenedText {
                            Text("…okay.")
                                .font(.system(size: 23, weight: .light, design: .serif))
                                .foregroundColor(.white.opacity(0.35))
                        } else {
                            Text(viewModel.scenario.prompt)
                                .font(.system(size: 23, weight: .light, design: .serif))
                                .foregroundColor(.white.opacity(0.90))
                                .lineSpacing(5)
                        }
                    }
                    .padding(.horizontal, 28)
                    .opacity(viewModel.promptOpacity)
                    .animation(.easeInOut(duration: 0.4), value: viewModel.promptOpacity)
                }
                .padding(.bottom, 22)
                .opacity(viewModel.scenarioOpacity)

                // ── RESPONSES / FEEDBACK ──────────────────────────
                if viewModel.showFeedback, let selected = viewModel.selectedResponse {
                    feedbackView(for: selected)
                        .offset(y: viewModel.feedbackOffset)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .padding(.horizontal, 20)
                } else {
                    responseCards
                        .opacity(viewModel.scenarioOpacity)
                        .opacity(viewModel.isPausing ? 0.35 : 1.0)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.isPausing)
                }

                Spacer(minLength: 12)
            }
        }
        .navigationBarHidden(true)
        .onAppear { viewModel.onAppear() }
        .alert("End Session?", isPresented: $viewModel.showExitAlert) {
            Button("End Session", role: .destructive) { dismiss() }
            Button("Keep Going", role: .cancel) { }
        } message: {
            Text("Your progress will be lost.")
        }
    }

    // MARK: - Response Cards

    var responseCards: some View {
        VStack(spacing: 10) {
            ForEach(Array(viewModel.scenario.responses.enumerated()), id: \.element.id) { index, response in
                ResponseCard(
                    label     : index < 4 ? ["A", "B", "C", "D"][index] : "—",
                    response  : response,
                    isSelected: viewModel.selectedResponse?.id == response.id,
                    isDimmed  : viewModel.selectedResponse != nil && viewModel.selectedResponse?.id != response.id,
                    auraColor : viewModel.engine.state.primaryColor,
                    onTap     : { viewModel.handleSelection(response) }
                )
                .disabled(viewModel.isPausing)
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
                    .font(.system(size: 9, weight: .bold))
                    .tracking(3)
                    .foregroundColor(alignmentColor(for: response.alignmentLevel))
                Spacer()
            }

            AlignmentBar(level: response.alignmentLevel)
                .frame(height: 3)

            Text(response.explanation)
                .font(.system(size: 14, weight: .light))
                .foregroundColor(.white.opacity(0.60))
                .lineSpacing(5.5)
                .fixedSize(horizontal: false, vertical: true)

            // Last scenario → "See Reflection", else "Next"
            let isLast = viewModel.currentIndex == viewModel.scenarios.count - 1
            Button(action: { viewModel.advance(persistingInto: modelContext) }) {
                HStack(spacing: 8) {
                    Text(isLast ? "See Reflection" : "Next")
                        .font(.system(size: 15, weight: .medium))
                        .tracking(0.3)
                    Image(systemName: isLast ? "checkmark" : "arrow.right")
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
                .overlay(LinearGradient(colors: [Color.white.opacity(0.07), Color.clear], startPoint: .top, endPoint: .bottom).clipShape(RoundedRectangle(cornerRadius: 20)))
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.white.opacity(0.07), lineWidth: 0.8))
        )
        .shadow(color: .black.opacity(0.16), radius: 14, x: 0, y: 6)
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
                center: UnitPoint(x: 0.5, y: 0.25), startRadius: 40, endRadius: 380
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
                    .foregroundColor(isSelected ? auraColor.opacity(0.90) : Color.white.opacity(0.22))
                    .frame(width: 18)
                    .animation(.easeInOut(duration: 0.22), value: isSelected)

                Text(response.text)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(isDimmed ? Color.white.opacity(0.20) : Color.white.opacity(0.84))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(3.5)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundColor(auraColor.opacity(0.75))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(colors: [Color.white.opacity(isSelected ? 0.09 : 0.04), Color.clear], startPoint: .top, endPoint: .bottom)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(isSelected ? auraColor.opacity(0.40) : Color.white.opacity(0.07), lineWidth: isSelected ? 1.2 : 0.8)
                    )
            )
            .shadow(color: isSelected ? auraColor.opacity(0.10) : Color.black.opacity(0.10), radius: isSelected ? 12 : 6, x: 0, y: 4)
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
                    .fill(LinearGradient(colors: [color, color.opacity(0.60)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * fill)
                    .shadow(color: color.opacity(0.50), radius: 4)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.85).delay(0.18)) { fill = target }
        }
    }
}

#Preview {
    PracticeView()
        .modelContainer(for: PracticeSession.self, inMemory: true)
}

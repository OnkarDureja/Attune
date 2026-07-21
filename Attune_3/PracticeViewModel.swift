//
//  PracticeViewModel.swift
//  Attune
//
//  Owns all state and business logic for the Practice Empathy flow.
//  PracticeView only renders this state and forwards user intent here —
//  it should not contain scoring, timing, or haptics logic itself.
//

import SwiftUI
import SwiftData
import Combine

@MainActor
final class PracticeViewModel: ObservableObject {

    // MARK: - Dependencies

    let engine = AuraEngine()
    let scenarios: [Scenario]

    init(scenarios: [Scenario] = ScenarioModel.all) {
        self.scenarios = scenarios
    }

    // MARK: - Published state (drives the UI)

    @Published var currentIndex: Int = 0
    @Published var selectedResponse: Response? = nil
    @Published var showFeedback = false
    @Published var correctCount = 0
    @Published var navigateToReflect = false
    @Published var scenarioOpacity: Double = 1.0
    @Published var feedbackOffset: CGFloat = 20
    @Published var isPausing = false
    @Published var promptOpacity: Double = 1.0
    @Published var showSoftenedText = false
    @Published var patternCounts: [ResponsePattern: Int] = [:]
    @Published var missedPatternCounts: [ResponsePattern: Int] = [:]
    @Published var showExitAlert = false

    /// Ensures the completed run is written to SwiftData exactly once.
    private var didPersistSession = false

    // MARK: - Derived state

    var scenario: Scenario { scenarios[currentIndex] }
    var isIntensiveScenario: Bool { currentIndex == Scenario.intensiveIndex }
    var hasStarted: Bool { currentIndex > 0 || selectedResponse != nil }

    var currentStability: Double {
        let total = currentIndex + 1
        return total > 0 ? Double(correctCount) / Double(total) : 1.0
    }

    var dominantPattern: ResponsePattern {
        patternCounts.max(by: { $0.value < $1.value })?.key ?? .validating
    }

    var dominantMissedPattern: ResponsePattern {
        missedPatternCounts.max(by: { $0.value < $1.value })?.key ?? dominantPattern
    }

    // MARK: - Lifecycle

    func onAppear() {
        engine.transition(to: .calm)
    }

    /// Called when the user taps the close (X) button.
    /// Returns `true` if the view should dismiss immediately (nothing to lose yet);
    /// otherwise shows the "End Session?" confirmation and returns `false`.
    func requestClose() -> Bool {
        guard hasStarted else { return true }
        showExitAlert = true
        return false
    }

    // MARK: - Selection logic

    func handleSelection(_ response: Response) {
        guard !isPausing else { return }

        patternCounts[response.pattern, default: 0] += 1
        if response.alignmentLevel != .high {
            missedPatternCounts[response.pattern, default: 0] += 1
        }

        switch response.alignmentLevel {
        case .high:
            haptic(.light)
            correctCount += 1
            engine.transition(to: .supportive)
            engine.update(stability: currentStability)
            reveal(response)

        case .medium:
            haptic(.medium)
            engine.transition(to: .neutral)
            engine.update(stability: currentStability)
            reveal(response)

        case .low:
            isPausing = true
            engine.transition(to: .invalidating)
            withAnimation(.easeInOut(duration: 0.5)) { promptOpacity = 0.50 }
            if isIntensiveScenario {
                withAnimation(.easeInOut(duration: 0.4)) { showSoftenedText = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in
                self?.haptic(.rigid)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { [weak self] in
                guard let self else { return }
                withAnimation(.easeInOut(duration: 0.35)) {
                    self.promptOpacity = 1.0
                    self.showSoftenedText = false
                }
                self.isPausing = false
                self.engine.update(stability: self.currentStability)
                self.reveal(response)
            }
        }
    }

    private func reveal(_ response: Response) {
        selectedResponse = response
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            showFeedback = true
            feedbackOffset = 0
        }
    }

    // MARK: - Advancing

    /// Advances to the next scenario, or finishes the run and persists it.
    /// - Parameter context: the SwiftData context to save the completed session into.
    func advance(persistingInto context: ModelContext) {
        haptic(.light)
        if currentIndex < scenarios.count - 1 {
            withAnimation(.easeOut(duration: 0.20)) { scenarioOpacity = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) { [weak self] in
                guard let self else { return }
                self.currentIndex += 1
                self.selectedResponse = nil
                self.showFeedback = false
                self.feedbackOffset = 20
                self.showSoftenedText = false
                self.engine.transition(to: .calm)
                withAnimation(.easeOut(duration: 0.45)) { self.scenarioOpacity = 1 }
            }
        } else {
            persistSession(into: context)
            navigateToReflect = true
        }
    }

    /// Writes the finished run to SwiftData. Idempotent — safe if called more than once.
    private func persistSession(into context: ModelContext) {
        guard !didPersistSession else { return }
        didPersistSession = true

        let session = PracticeSession(
            alignedCount: correctCount,
            totalScenarios: scenarios.count,
            finalStability: currentStability,
            dominantPattern: dominantPattern
        )
        context.insert(session)
    }

    // MARK: - Helpers

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

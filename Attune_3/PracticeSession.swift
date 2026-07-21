//
//  PracticeSession.swift
//  Attune
//
//  On-device record of a completed Practice Empathy run, persisted with SwiftData.
//  The `[PracticeSession]` extension derives the aggregate stats shown on the home screen.
//

import Foundation
import SwiftData

@Model
final class PracticeSession {
    /// When the run was completed.
    var date: Date
    /// Number of high-alignment ("present") responses chosen.
    var alignedCount: Int
    /// Total scenarios in the run.
    var totalScenarios: Int
    /// Final aura stability at the end of the run (0...1).
    var finalStability: Double
    /// Raw value of the dominant `ResponsePattern` the user leaned on.
    var dominantPatternRaw: String

    init(
        date: Date = .now,
        alignedCount: Int,
        totalScenarios: Int,
        finalStability: Double,
        dominantPattern: ResponsePattern
    ) {
        self.date = date
        self.alignedCount = alignedCount
        self.totalScenarios = totalScenarios
        self.finalStability = finalStability
        self.dominantPatternRaw = dominantPattern.rawValue
    }

    /// Alignment for this single run, 0...1.
    var alignmentPercent: Double {
        totalScenarios > 0 ? Double(alignedCount) / Double(totalScenarios) : 0
    }

    var dominantPattern: ResponsePattern {
        ResponsePattern(rawValue: dominantPatternRaw) ?? .validating
    }
}

// MARK: - Aggregate stats

extension Array where Element == PracticeSession {

    /// Consecutive-day streak counting back from today (or yesterday, so a streak
    /// isn't broken until a full day is missed).
    var currentStreak: Int {
        guard !isEmpty else { return 0 }

        let calendar = Calendar.current
        // Unique days that have at least one session, newest first.
        let days = Set(map { calendar.startOfDay(for: $0.date) })
            .sorted(by: >)

        guard let mostRecent = days.first else { return 0 }

        let today = calendar.startOfDay(for: .now)
        let daysSinceLast = calendar.dateComponents([.day], from: mostRecent, to: today).day ?? 0
        // If the last session wasn't today or yesterday, the streak is over.
        guard daysSinceLast <= 1 else { return 0 }

        var streak = 1
        var expected = mostRecent
        for day in days.dropFirst() {
            guard let previous = calendar.date(byAdding: .day, value: -1, to: expected) else { break }
            if day == previous {
                streak += 1
                expected = previous
            } else {
                break
            }
        }
        return streak
    }

    /// Best single-run alignment as a percentage (0...100).
    var bestAlignmentPercent: Int {
        let best = map(\.alignmentPercent).max() ?? 0
        return Int((best * 100).rounded())
    }

    /// Average alignment across all runs as a percentage (0...100).
    var averageAlignmentPercent: Int {
        guard !isEmpty else { return 0 }
        let total = reduce(0.0) { $0 + $1.alignmentPercent }
        return Int((total / Double(count) * 100).rounded())
    }
}

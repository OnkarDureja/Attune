//
//  AuraEngine.swift
//  Attune_3
//

import SwiftUI
import Combine

enum AuraState {
    case calm, supportive, invalidating, neutral

    var primaryColor: Color {
        switch self {
        case .calm:         return Color(red: 0.2, green: 0.5, blue: 1.0)
        case .supportive:   return Color(red: 0.2, green: 0.85, blue: 0.65)
        case .invalidating: return Color(red: 0.9, green: 0.3, blue: 0.3)
        case .neutral:      return Color(red: 0.5, green: 0.4, blue: 0.9)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .calm:         return Color(red: 0.1, green: 0.3, blue: 0.8)
        case .supportive:   return Color(red: 0.1, green: 0.7, blue: 0.5)
        case .invalidating: return Color(red: 0.7, green: 0.15, blue: 0.15)
        case .neutral:      return Color(red: 0.3, green: 0.2, blue: 0.7)
        }
    }
}

@MainActor
class AuraEngine: ObservableObject {
    @Published var state      : AuraState = .calm
    @Published var pulseScale : CGFloat   = 1.0
    @Published var glowOpacity: Double    = 0.6
    @Published var stability  : Double    = 1.0

    private var pulseTask: Task<Void, Never>?

    init() {
        startBreathingPulse()
    }

    func transition(to newState: AuraState) {
        withAnimation(.easeInOut(duration: 0.8)) {
            state = newState
        }
    }

    func update(stability newStability: Double) {
        let clamped = max(0.0, min(1.0, newStability))
        withAnimation(.easeInOut(duration: 1.2)) {
            stability = clamped
        }
        startBreathingPulse()
    }

    func startBreathingPulse() {
        pulseTask?.cancel()
        pulseTask = Task {
            while !Task.isCancelled {
                let duration    = 1.4 + (stability * 1.1)
                let scaleHigh   : CGFloat = 1.04 + CGFloat(stability * 0.06)
                let scaleLow    : CGFloat = 0.94 + CGFloat(stability * 0.02)
                let opacityHigh = 0.50 + (stability * 0.25)
                let opacityLow  = 0.30 + (stability * 0.15)

                withAnimation(.easeInOut(duration: duration)) {
                    pulseScale  = scaleHigh
                    glowOpacity = opacityHigh
                }
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                guard !Task.isCancelled else { break }

                withAnimation(.easeInOut(duration: duration)) {
                    pulseScale  = scaleLow
                    glowOpacity = opacityLow
                }
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            }
        }
    }

    deinit {
        pulseTask?.cancel()
    }
}

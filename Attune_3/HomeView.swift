//
//  HomeView.swift
//  Attune_3
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @StateObject private var engine = AuraEngine()
    @State private var phase1: Bool = false
    @State private var phase2: Bool = false
    @State private var phase3: Bool = false

    // Live practice history — drives the progress strip.
    @Query(sort: \PracticeSession.date, order: .reverse) private var sessions: [PracticeSession]

    @ScaledMetric(relativeTo: .largeTitle) private var heroFontSize: CGFloat = 34
    @ScaledMetric(relativeTo: .caption)    private var brandFontSize: CGFloat = 11

    var body: some View {
        NavigationStack {
            ZStack {
                backgroundLayer

                VStack(alignment: .leading, spacing: 0) {

                    // MARK: Brand label
                    Text("ATTUNE")
                        .font(.system(size: brandFontSize, weight: .medium))
                        .tracking(4)
                        .foregroundColor(.white.opacity(0.40))
                        .padding(.top, 64)
                        .padding(.horizontal, 28)
                        .opacity(phase1 ? 1 : 0)

                    Spacer()

                    AuraView(engine: engine, size: 190)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .offset(y: -10)
                        .opacity(phase1 ? 1 : 0)
                        .animation(.easeOut(duration: 0.9).delay(0.1), value: phase1)

                    Spacer()

                    // MARK: Hero copy
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Learn to\nHold Space.")
                            .font(.system(size: heroFontSize, weight: .light, design: .serif))
                            .foregroundColor(.white.opacity(0.90))
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Emotional presence, practiced before the moment arrives.")
                            .font(.subheadline)
                            .fontWeight(.light)
                            .foregroundColor(.white.opacity(0.46))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 28)
                    .opacity(phase2 ? 1 : 0)
                    .offset(y: phase2 ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.25), value: phase2)
                    .padding(.bottom, sessions.isEmpty ? 36 : 20)

                    // MARK: Progress strip (only after first completed session)
                    if !sessions.isEmpty {
                        SessionProgressStrip(sessions: sessions)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 28)
                            .opacity(phase2 ? 1 : 0)
                            .offset(y: phase2 ? 0 : 10)
                            .animation(.easeOut(duration: 0.6).delay(0.32), value: phase2)
                    }

                    // MARK: CTA buttons — both full-width primary style
                    VStack(spacing: 12) {

                        // ── PRIMARY 1 · In The Moment ──────────────────────────────
                        NavigationLink(destination: SupportToolkitView()) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(Color(red: 0.05, green: 0.08, blue: 0.20).opacity(0.55))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "heart.circle")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.14).opacity(0.80))
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("In The Moment")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .tracking(0.2)
                                        .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.14))

                                    Text("Support someone right now")
                                        .font(.caption)
                                        .fontWeight(.regular)
                                        .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.14).opacity(0.58))
                                }

                                Spacer()

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.14).opacity(0.65))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.65, green: 0.78, blue: 1.00),
                                                Color(red: 0.42, green: 0.58, blue: 0.96)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .shadow(
                                color: Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.38),
                                radius: 18, x: 0, y: 7
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                        // ── PRIMARY 2 · Practice Empathy ──────────────────────────
                        NavigationLink(destination: PracticeView()) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(Color(red: 0.10, green: 0.05, blue: 0.22).opacity(0.50))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "brain.head.profile")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(Color(red: 0.10, green: 0.06, blue: 0.22).opacity(0.80))
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Practice Empathy")
                                        .font(.body)
                                        .fontWeight(.semibold)
                                        .tracking(0.2)
                                        .foregroundColor(Color(red: 0.92, green: 0.88, blue: 1.00))

                                    Text("Scenario-based emotional training")
                                        .font(.caption)
                                        .fontWeight(.regular)
                                        .foregroundColor(Color(red: 0.92, green: 0.88, blue: 1.00).opacity(0.58))
                                }

                                Spacer()

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(red: 0.92, green: 0.88, blue: 1.00).opacity(0.60))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.48, green: 0.32, blue: 0.88),
                                                Color(red: 0.28, green: 0.18, blue: 0.68)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        // Subtle grain shimmer on top edge
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.12),
                                                Color.clear
                                            ],
                                            startPoint: .top,
                                            endPoint: .center
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                    )
                            )
                            .shadow(
                                color: Color(red: 0.38, green: 0.22, blue: 0.78).opacity(0.42),
                                radius: 18, x: 0, y: 7
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 52)
                    .opacity(phase3 ? 1 : 0)
                    .offset(y: phase3 ? 0 : 12)
                    .animation(.spring(response: 0.5, dampingFraction: 0.82).delay(0.45), value: phase3)
                }
            }
            .navigationBarHidden(true)
            .dynamicTypeSize(.xSmall ... .accessibility1)
        }
        .onAppear {
            engine.transition(to: .calm)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { phase1 = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) { phase2 = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) { phase3 = true }
        }
    }

    var backgroundLayer: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08).ignoresSafeArea()
            RadialGradient(
                colors: [
                    Color(red: 0.12, green: 0.16, blue: 0.38).opacity(0.40),
                    Color.clear
                ],
                center: UnitPoint(x: 0.5, y: 0.35),
                startRadius: 40,
                endRadius: 420
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Session Progress Strip

/// Compact three-metric strip (day streak · sessions · best score),
/// shown on the home screen once the user has completed at least one run.
struct SessionProgressStrip: View {
    let sessions: [PracticeSession]

    var body: some View {
        HStack(spacing: 0) {
            metric(value: "\(sessions.currentStreak)",
                   unit: sessions.currentStreak == 1 ? "day streak" : "day streak",
                   systemImage: "flame")

            divider

            metric(value: "\(sessions.count)",
                   unit: sessions.count == 1 ? "session" : "sessions",
                   systemImage: "circle.grid.2x2")

            divider

            metric(value: "\(sessions.bestAlignmentPercent)%",
                   unit: "best",
                   systemImage: "sparkles")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(Color.white.opacity(0.07), lineWidth: 0.8)
                )
        )
    }

    private func metric(value: String, unit: String, systemImage: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.40))
                Text(value)
                    .font(.system(size: 18, weight: .light, design: .serif))
                    .foregroundColor(.white.opacity(0.92))
            }
            Text(unit.uppercased())
                .font(.system(size: 8, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.30))
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.08))
            .frame(width: 0.8, height: 28)
    }
}

struct PrimaryButton: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.body).fontWeight(.regular)
            .foregroundColor(Color(red: 0.06, green: 0.06, blue: 0.12))
            .frame(maxWidth: .infinity).frame(height: 56)
            .background(RoundedRectangle(cornerRadius: 18).fill(LinearGradient(
                colors: [Color(red: 0.65, green: 0.78, blue: 1.0), Color(red: 0.42, green: 0.58, blue: 0.96)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )))
    }
}

struct SecondaryButton: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.subheadline).fontWeight(.light)
            .foregroundColor(.white.opacity(0.65))
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(RoundedRectangle(cornerRadius: 18).fill(.ultraThinMaterial))
    }
}

#Preview {
    HomeView()
        .modelContainer(for: PracticeSession.self, inMemory: true)
}

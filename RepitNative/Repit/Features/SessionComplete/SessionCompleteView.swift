import SwiftUI

struct SessionCompleteView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let reps: Int
    let totalSessions: Int
    let durationSec: Int?
    let practiceIntention: String
    let currentStreak: Int
    let displayName: String
    let freeSessionsRemaining: Int
    let isPremium: Bool
    var onDismiss: () -> Void
    var onSameAgain: () -> Void

    @State private var celebrationPulse = false

    private let successGreen = Color(red: 52 / 255, green: 211 / 255, blue: 153 / 255)
    private let successMuted = Color(red: 52 / 255, green: 211 / 255, blue: 153 / 255, opacity: 0.85)

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                VStack(spacing: RepitTheme.Spacing.m) {
                    ZStack {
                        Circle()
                            .fill(successGreen.opacity(0.12))
                            .frame(width: 80, height: 80)
                        Circle()
                            .stroke(successGreen.opacity(0.28), lineWidth: 1)
                            .frame(width: 80, height: 80)
                        Image(systemName: "checkmark")
                            .font(.title.weight(.semibold))
                            .foregroundStyle(successGreen)
                            .symbolEffect(.bounce, value: celebrationPulse)
                    }
                    .padding(.bottom, RepitTheme.Spacing.xs)

                    Text(DisplayName.sessionCompleteGreeting(displayName: displayName))
                        .font(RepitTheme.Typography.title)
                        .foregroundStyle(RepitTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text(statsHeadline)
                        .font(RepitTheme.Typography.title.weight(.semibold))
                        .foregroundStyle(successMuted)
                        .monospacedDigit()
                        .multilineTextAlignment(.center)

                    Text("Rest here a moment.")
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textSecondary)

                    completionLine
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .multilineTextAlignment(.center)

                    if !practiceIntention.isEmpty {
                        Text("“\(practiceIntention)”")
                            .font(RepitTheme.Typography.caption)
                            .italic()
                            .foregroundStyle(RepitTheme.Colors.accent.opacity(0.75))
                            .multilineTextAlignment(.center)
                    }

                    if let streakLine {
                        Text(streakLine)
                            .font(RepitTheme.Typography.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(RepitTheme.Colors.accent.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }

                    Text(journeyLine)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)

                    if let freeLine {
                        Text(freeLine)
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    }

                    Button(action: onSameAgain) {
                        Text("Same practice again")
                            .font(RepitTheme.Typography.body.weight(.semibold))
                            .foregroundStyle(Color(red: 3 / 255, green: 7 / 255, blue: 18 / 255))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, RepitTheme.Spacing.m)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(successGreen)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, RepitTheme.Spacing.s)

                    Button(action: onDismiss) {
                        Text("Done")
                            .font(RepitTheme.Typography.body)
                            .foregroundStyle(RepitTheme.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, RepitTheme.Spacing.s)
                    }
                    .buttonStyle(.plain)
                }
                .padding(RepitTheme.Spacing.l)
                .frame(maxWidth: 400)
                .repitGlassCard(cornerRadius: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .strokeBorder(successGreen.opacity(0.22), lineWidth: 1)
                )
                .padding(.horizontal, RepitTheme.Spacing.m)
                .padding(.bottom, RepitTheme.Spacing.xl)
            }
        }
        .accessibilityAddTraits(.isModal)
        .onAppear {
            guard !reduceMotion else { return }
            celebrationPulse = true
        }
        .sensoryFeedback(.success, trigger: celebrationPulse)
    }

    private var statsHeadline: String {
        if let durationSec {
            return "\(reps.formatted()) reps · \(FormatDuration.string(seconds: Double(durationSec)))"
        }
        return "\(reps.formatted()) reps"
    }

    private var completionLine: Text {
        let repText = Text("\(reps.formatted())").foregroundStyle(successMuted).fontWeight(.semibold)
        if let durationSec {
            let durationText = Text(FormatDuration.string(seconds: Double(durationSec)))
                .foregroundStyle(successMuted)
                .fontWeight(.semibold)
            return Text("You completed ") + repText + Text(" repetitions in ") + durationText + Text(".")
        }
        return Text("You completed ") + repText + Text(" repetitions.")
    }

    private var streakLine: String? {
        if currentStreak > 1 {
            return "\(currentStreak)-day streak — keep it going tomorrow"
        }
        if currentStreak == 1 {
            return "Day 1 streak started — come back tomorrow"
        }
        return nil
    }

    private var journeyLine: String {
        totalSessions == 1 ? "1 session in your journey" : "\(totalSessions) sessions in your journey"
    }

    private var freeLine: String? {
        guard !isPremium, freeSessionsRemaining > 0 else { return nil }
        let noun = freeSessionsRemaining == 1 ? "session" : "sessions"
        return "\(freeSessionsRemaining) free \(noun) remaining"
    }
}
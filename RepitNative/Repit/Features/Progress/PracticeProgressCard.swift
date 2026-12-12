import SwiftUI

struct PracticeProgressCard: View {
    let totalSessions: Int
    let totalReps: Int
    let currentStreak: Int
    let longestStreak: Int
    let repsThisWeek: Int
    var onTap: (() -> Void)?

    init(
        totalSessions: Int,
        totalReps: Int,
        currentStreak: Int,
        longestStreak: Int,
        repsThisWeek: Int,
        onTap: (() -> Void)? = nil
    ) {
        self.totalSessions = totalSessions
        self.totalReps = totalReps
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.repsThisWeek = repsThisWeek
        self.onTap = onTap
    }

    var body: some View {
        Group {
            if let onTap {
                Button(action: onTap) {
                    cardContent
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens settings and recent sessions")
            } else {
                cardContent
            }
        }
        .accessibilityElement(children: onTap == nil ? .combine : .ignore)
        .accessibilityLabel("Practice progress")
        .accessibilityAddTraits(onTap == nil ? [] : .isButton)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text("Progress")
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                    .textCase(.uppercase)
                    .kerning(1.2)
                Spacer(minLength: 0)
                if onTap != nil {
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                }
            }

            Text(summaryLine)
                .font(RepitTheme.Typography.caption)
                .foregroundStyle(RepitTheme.Colors.textSecondary)

            HStack(spacing: RepitTheme.Spacing.xs) {
                statCell(value: currentStreak, label: "Day streak", valueColor: RepitTheme.Colors.accent)
                statCell(value: longestStreak, label: "Best streak", valueColor: RepitTheme.Colors.textPrimary)
                statCell(value: repsThisWeek, label: "Reps (7d)", valueColor: RepitTheme.Colors.textPrimary, useGrouping: true)
            }

            if currentStreak == 0, totalSessions > 0 {
                Text("Streak counts consecutive calendar days with practice. Finish a session today to start or extend your streak.")
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(RepitTheme.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    private var summaryLine: String {
        let sessions = totalSessions == 1 ? "1 session" : "\(totalSessions) sessions"
        return "\(sessions) · \(totalReps.formatted()) reps"
    }

    private func statCell(value: Int, label: String, valueColor: Color, useGrouping: Bool = false) -> some View {
        VStack(spacing: RepitTheme.Spacing.xxs) {
            Text(useGrouping ? value.formatted() : "\(value)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(valueColor)
            Text(label)
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, RepitTheme.Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.black.opacity(0.35))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(RepitTheme.Colors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
    }
}
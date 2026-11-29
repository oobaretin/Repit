import SwiftUI

struct PracticeProgressCard: View {
    let totalSessions: Int
    let totalReps: Int
    let currentStreak: Int
    let longestStreak: Int
    let repsThisWeek: Int

    var body: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.s) {
            Text("Progress")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .textCase(.uppercase)
                .kerning(1.2)

            Text(summaryLine)
                .font(RepitTheme.Typography.caption)
                .foregroundStyle(RepitTheme.Colors.textSecondary)

            HStack(spacing: RepitTheme.Spacing.xs) {
                statCell(value: currentStreak, label: "Day streak", valueColor: RepitTheme.Colors.accent)
                statCell(value: longestStreak, label: "Best streak", valueColor: RepitTheme.Colors.textPrimary)
                statCell(value: repsThisWeek, label: "Reps (7d)", valueColor: RepitTheme.Colors.textPrimary, useGrouping: true)
            }
        }
        .padding(RepitTheme.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Practice progress")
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
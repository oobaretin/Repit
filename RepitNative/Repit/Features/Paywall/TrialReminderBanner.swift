import SwiftUI

struct TrialReminderBanner: View {
    let daysLeft: Int
    var onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: RepitTheme.Spacing.s) {
            VStack(alignment: .leading, spacing: RepitTheme.Spacing.xxs) {
                Text("Your trial ends in \(daysLeft) day\(daysLeft == 1 ? "" : "s")")
                    .font(RepitTheme.Typography.caption.weight(.semibold))
                    .foregroundStyle(RepitTheme.Colors.textPrimary)
                Text("Subscribe anytime to keep practicing without interruption.")
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textSecondary)
            }
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
            }
            .buttonStyle(.plain)
            .frame(minWidth: RepitTheme.Spacing.minTouchTarget, minHeight: RepitTheme.Spacing.minTouchTarget)
            .accessibilityLabel("Dismiss")
        }
        .padding(RepitTheme.Spacing.m)
        .repitGlassCard(cornerRadius: 14)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(RepitTheme.Colors.accent.opacity(0.25), lineWidth: 1)
        )
    }
}
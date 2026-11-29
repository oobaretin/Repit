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
                    .padding(8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss")
        }
        .padding(RepitTheme.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(RepitTheme.Colors.accent.opacity(0.12))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(RepitTheme.Colors.accent.opacity(0.25)))
        )
    }
}
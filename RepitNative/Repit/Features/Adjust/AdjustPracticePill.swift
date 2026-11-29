import SwiftUI

struct AdjustPracticePill: View {
    let summary: String
    let intention: String
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: RepitTheme.Spacing.s) {
                VStack(alignment: .leading, spacing: RepitTheme.Spacing.xxs) {
                    Text("Adjust practice")
                        .font(RepitTheme.Typography.labelMeta)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .textCase(.uppercase)
                        .kerning(1.2)

                    Text(summary)
                        .font(RepitTheme.Typography.body)
                        .foregroundStyle(RepitTheme.Colors.textPrimary)

                    if !intention.isEmpty {
                        Text("“\(intention)”")
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.accent.opacity(0.75))
                            .italic()
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
            }
            .padding(RepitTheme.Spacing.m)
            .frame(maxWidth: .infinity, minHeight: RepitTheme.Spacing.minTouchTarget, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(RepitTheme.Colors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Adjust practice")
        .accessibilityValue(summary)
    }
}
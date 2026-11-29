import SwiftUI

/// Shared ring used in onboarding demo and tap-along.
struct OnboardingMiniCircle: View {
    let progress: Double
    let count: Int
    let topLabel: String
    var isButton: Bool = false
    var action: (() -> Void)?

    private let size: CGFloat = 220
    private let lineWidth: CGFloat = 7

    var body: some View {
        let content = ZStack {
            Circle()
                .fill(RepitTheme.Colors.accent.opacity(0.05))
                .overlay(Circle().stroke(RepitTheme.Colors.accent.opacity(0.15), lineWidth: 1))

            Circle()
                .stroke(Color(white: 0.25).opacity(0.8), lineWidth: 6)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [RepitTheme.Colors.accent.opacity(0.7), RepitTheme.Colors.accent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text(topLabel)
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                    .textCase(.uppercase)
                    .kerning(2)
                    .multilineTextAlignment(.center)

                Text("\(count)")
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .foregroundStyle(RepitTheme.Colors.textPrimary)
                    .monospacedDigit()
            }
        }
        .frame(width: size, height: size)

        if isButton, let action {
            Button(action: action) { content }
                .buttonStyle(.plain)
                .accessibilityLabel("Tap to count a repetition")
        } else {
            content
                .accessibilityHidden(true)
        }
    }
}
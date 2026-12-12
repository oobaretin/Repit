import SwiftUI

/// Shared ring used in onboarding demo and tap-along (Liquid Glass parity with practice circle).
struct OnboardingMiniCircle: View {
    let progress: Double
    let count: Int
    let topLabel: String
    var isButton: Bool = false
    var action: (() -> Void)?

    private let size: CGFloat = 220
    private let lineWidth: CGFloat = 8

    var body: some View {
        let content = ZStack {
            Circle()
                .fill(RepitGlass.glowGradient)
                .blur(radius: 18)
                .opacity(0.35 + 0.25 * progress)
                .scaleEffect(1.05)

            Circle()
                .fill(.ultraThinMaterial)
                .overlay(
                    Circle()
                        .fill(RepitTheme.Colors.accent.opacity(RepitGlass.circlePlateOpacity))
                )
                .overlay(
                    Circle()
                        .strokeBorder(RepitGlass.edgeGradient, lineWidth: 1)
                )

            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [
                            RepitTheme.Colors.accent.opacity(0.45),
                            RepitTheme.Colors.accent,
                            RepitTheme.Colors.accentMuted,
                        ],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: RepitTheme.Colors.accent.opacity(0.3), radius: 8)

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
                    .shadow(color: RepitTheme.Colors.accent.opacity(0.25), radius: 8)
                    .monospacedDigit()
                    .contentTransition(.numericText())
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
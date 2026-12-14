import SwiftUI

/// Shared ring used in onboarding demo and tap-along (Liquid Glass parity with practice circle).
struct OnboardingMiniCircle: View {
    let progress: Double
    let count: Int
    let topLabel: String
    var isButton: Bool = false
    var action: (() -> Void)?

    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 220
    @ScaledMetric(relativeTo: .largeTitle) private var countFontSize: CGFloat = 48

    private var lineWidth: CGFloat { ringSize * (8 / 220) }

    var body: some View {
        let content = ZStack {
            Circle()
                .fill(RepitGlass.glowGradient)
                .blur(radius: ringSize * (18 / 220))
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
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)

                Text("\(count)")
                    .font(.system(size: countFontSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(RepitTheme.Colors.textPrimary)
                    .shadow(color: RepitTheme.Colors.accent.opacity(0.25), radius: 8)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
        }
        .frame(width: ringSize, height: ringSize)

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
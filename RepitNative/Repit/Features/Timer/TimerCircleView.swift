import SwiftUI

struct TimerCircleView: View {
    let progress: Double
    let title: String
    let topCaption: String
    let bottomHint: String
    let isRunning: Bool
    let reduceMotion: Bool
    var onTap: () -> Void

    private let ringSize: CGFloat = 280
    private let lineWidth: CGFloat = 10

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .stroke(RepitTheme.Colors.surface, lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                RepitTheme.Colors.accent.opacity(0.6),
                                RepitTheme.Colors.accent,
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion ? nil : RepitTheme.Motion.springSnappy, value: progress)

                VStack(spacing: RepitTheme.Spacing.xs) {
                    Text(topCaption)
                        .font(RepitTheme.Typography.labelMeta)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .textCase(.uppercase)
                        .kerning(1.6)
                        .opacity(topCaption.isEmpty ? 0 : 1)
                        .frame(minHeight: 14)

                    Text(title)
                        .font(.system(size: 56, weight: .semibold, design: .rounded))
                        .foregroundStyle(RepitTheme.Colors.textPrimary)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .accessibilityLabel(accessibilityCountLabel)

                    if !bottomHint.isEmpty {
                        Text(bottomHint)
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textSecondary)
                            .padding(.top, RepitTheme.Spacing.xxs)
                    }
                }
                .padding(RepitTheme.Spacing.l)
            }
            .frame(width: ringSize, height: ringSize)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityActionLabel)
        .accessibilityHint(bottomHint.isEmpty ? topCaption : bottomHint)
        .accessibilityAddTraits(.isButton)
    }

    private var accessibilityActionLabel: String {
        if bottomHint.isEmpty {
            return accessibilityCountLabel
        }
        return "\(accessibilityCountLabel). \(bottomHint)"
    }

    private var accessibilityCountLabel: String {
        isRunning ? "Rep \(title)" : "Target \(title)"
    }
}
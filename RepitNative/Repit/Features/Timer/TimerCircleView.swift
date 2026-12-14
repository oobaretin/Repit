import SwiftUI

struct TimerCircleView: View {
  @Bindable var viewModel: TimerViewModel
  let topCaption: String
  let bottomHint: String
  let reduceMotion: Bool
  var onTap: () -> Void

  private let ringSize: CGFloat = 292
  private let lineWidth: CGFloat = 11

  @ScaledMetric(relativeTo: .largeTitle) private var centerFontSize: CGFloat = 56

  @State private var repNumberScale: CGFloat = 1
  @State private var tickFlash: CGFloat = 0

  private var usesTimeline: Bool {
    viewModel.phase == .running || viewModel.phase == .paused
  }

  var body: some View {
    Button(action: onTap) {
      Group {
        if usesTimeline, !reduceMotion {
          TimelineView(.animation(minimumInterval: 1 / 60)) { context in
            circleLayers(
              progress: viewModel.continuousProgress(at: context.date),
              glow: viewModel.glowIntensity(at: context.date)
            )
          }
        } else {
          circleLayers(
            progress: viewModel.continuousProgress(),
            glow: viewModel.glowIntensity()
          )
        }
      }
      .frame(width: ringSize, height: ringSize)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(accessibilityActionLabel)
    .accessibilityHint(bottomHint.isEmpty ? topCaption : bottomHint)
    .accessibilityAddTraits(.isButton)
    .onChange(of: viewModel.repTickSignal) { _, _ in
      guard !reduceMotion else { return }
      withAnimation(.spring(response: 0.22, dampingFraction: 0.62)) {
        repNumberScale = 1.06
        tickFlash = 1
      }
      withAnimation(.easeOut(duration: 0.45)) {
        tickFlash = 0
      }
      withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
        repNumberScale = 1
      }
    }
  }

  @ViewBuilder
  private func circleLayers(progress: Double, glow: Double) -> some View {
    ZStack {
      Circle()
        .fill(RepitGlass.glowGradient)
        .blur(radius: 28)
        .opacity(0.25 + 0.55 * glow + tickFlash * 0.25)
        .scaleEffect(1.02 + tickFlash * 0.04)

      Circle()
        .fill(.ultraThinMaterial)
        .overlay(
          Circle()
            .fill(RepitTheme.Colors.accent.opacity(RepitGlass.circlePlateOpacity))
        )
        .overlay(
          Circle()
            .strokeBorder(
              LinearGradient(
                colors: [
                  Color.white.opacity(0.18),
                  RepitTheme.Colors.accent.opacity(0.25),
                  Color.white.opacity(0.06),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              ),
              lineWidth: 1
            )
        )

      Circle()
        .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)

      Circle()
        .trim(from: 0, to: progress)
        .stroke(
          AngularGradient(
            gradient: Gradient(colors: [
              RepitTheme.Colors.accent.opacity(0.35 + 0.4 * glow),
              RepitTheme.Colors.accent,
              RepitTheme.Colors.accentMuted,
            ]),
            center: .center
          ),
          style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        )
        .rotationEffect(.degrees(-90))
        .shadow(color: RepitTheme.Colors.accent.opacity(0.35 + 0.45 * glow), radius: 10 + 8 * glow)

      VStack(spacing: RepitTheme.Spacing.xs) {
        Text(topCaption)
          .font(RepitTheme.Typography.labelMeta)
          .foregroundStyle(RepitTheme.Colors.textTertiary)
          .textCase(.uppercase)
          .kerning(1.6)
          .opacity(topCaption.isEmpty ? 0 : 1)
          .frame(minHeight: 14)

        Text(viewModel.centerTitle)
          .font(.system(size: centerFontSize, weight: .semibold, design: .rounded))
          .foregroundStyle(RepitTheme.Colors.textPrimary)
          .shadow(color: RepitTheme.Colors.accent.opacity(0.35 * glow), radius: 12)
          .monospacedDigit()
          .contentTransition(.numericText())
          .scaleEffect(repNumberScale)
          .animation(reduceMotion ? nil : .smooth(duration: 0.28), value: viewModel.centerTitle)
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
  }

  private var accessibilityActionLabel: String {
    if bottomHint.isEmpty {
      return accessibilityCountLabel
    }
    return "\(accessibilityCountLabel). \(bottomHint)"
  }

  private var accessibilityCountLabel: String {
    viewModel.phase == .running || (viewModel.phase == .paused && viewModel.currentRep > 0)
      ? "Rep \(viewModel.centerTitle)"
      : "Target \(viewModel.centerTitle)"
  }
}
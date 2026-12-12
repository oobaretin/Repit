import SwiftData
import SwiftUI

struct OnboardingFlowView: View {
    @Bindable var settings: PracticeSettings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step = 0
    @State private var tapAlongDone = false
    @State private var nameInput = ""

    private var steps: [OnboardingStepContent] { RepitSubscription.onboardingSteps }
    private var current: OnboardingStepContent { steps[step] }
    private var isLast: Bool { step == steps.count - 1 }

    var body: some View {
        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()

            Circle()
                .fill(RepitGlass.glowGradient)
                .frame(width: 320, height: 320)
                .blur(radius: 48)
                .opacity(0.3)
                .offset(y: -80)

            VStack(spacing: RepitTheme.Spacing.l) {
                progressDots
                    .padding(.top, RepitTheme.Spacing.l)

                ScrollView {
                    VStack(spacing: RepitTheme.Spacing.m) {
                        stepVisuals

                        VStack(spacing: RepitTheme.Spacing.m) {
                            Text(current.headline)
                                .font(RepitTheme.Typography.title)
                                .foregroundStyle(RepitTheme.Colors.textPrimary)
                                .multilineTextAlignment(.center)

                            Text(current.body)
                                .font(RepitTheme.Typography.body)
                                .foregroundStyle(RepitTheme.Colors.textSecondary)
                                .multilineTextAlignment(.center)

                            if isLast, let prompt = current.namePrompt {
                                nameField(prompt: prompt, hint: current.nameHint ?? "")
                            }
                        }
                        .padding(RepitTheme.Spacing.m)
                        .repitGlassCard()
                    }
                    .padding(.horizontal, RepitTheme.Spacing.l)
                    .frame(maxWidth: 440)
                }

                VStack(spacing: RepitTheme.Spacing.s) {
                    Button(action: handleNext) {
                        Text(primaryButtonTitle)
                            .font(RepitTheme.Typography.body.weight(.semibold))
                            .foregroundStyle(Color(red: 3 / 255, green: 7 / 255, blue: 18 / 255))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, RepitTheme.Spacing.m)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(RepitTheme.Colors.accent)
                            )
                            .shadow(color: RepitTheme.Colors.accent.opacity(0.4), radius: 12, y: 4)
                    }
                    .buttonStyle(.plain)
                    .disabled(step == 1 && !reduceMotion && !tapAlongDone)

                    if isLast {
                        Button("Skip") { finish(saveName: false) }
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    }
                }
                .padding(.horizontal, RepitTheme.Spacing.l)
                .padding(.bottom, RepitTheme.Spacing.l)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var stepVisuals: some View {
        switch step {
        case 0:
            OnboardingBrandMark()
                .padding(.vertical, RepitTheme.Spacing.l)
        case 1:
            if reduceMotion {
                OnboardingMiniCircle(progress: 0.35, count: 2, topLabel: "3 remaining")
                    .padding(.vertical, RepitTheme.Spacing.m)
            } else {
                OnboardingRhythmDemoView()
                OnboardingTapAlongView { tapAlongDone = true }
            }
        default:
            OnboardingLockPreview()
                .padding(.vertical, RepitTheme.Spacing.m)
        }
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(0 ..< steps.count, id: \.self) { index in
                Capsule()
                    .fill(
                        index == step
                            ? RepitTheme.Colors.accent
                            : (index < step ? RepitTheme.Colors.accent.opacity(0.5) : Color.gray.opacity(0.35))
                    )
                    .frame(width: index == step ? 32 : 16, height: 6)
            }
        }
        .accessibilityHidden(true)
    }

    private var primaryButtonTitle: String {
        if isLast { return "Begin practice" }
        if step == 1, !tapAlongDone, !reduceMotion { return "Tap the circle above" }
        return "Continue"
    }

    private func nameField(prompt: String, hint: String) -> some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            Text(prompt)
                .font(RepitTheme.Typography.caption)
                .foregroundStyle(RepitTheme.Colors.textPrimary)
            Text(hint)
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
            TextField("Alex", text: $nameInput)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(RepitTheme.Spacing.m)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                        )
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, RepitTheme.Spacing.s)
    }

    private func handleNext() {
        if isLast {
            finish(saveName: true)
            return
        }
        step += 1
    }

    private func finish(saveName: Bool) {
        if saveName {
            let normalized = DisplayName.normalize(nameInput)
            if !normalized.isEmpty {
                settings.displayName = normalized
            }
        }
        settings.onboardingComplete = true
        SettingsStore.save(modelContext)
    }
}

private struct OnboardingBrandMark: View {
    var body: some View {
        BrandRingView(size: 128)
            .shadow(color: RepitTheme.Colors.accent.opacity(0.4), radius: 20)
    }
}

private struct OnboardingLockPreview: View {
    var body: some View {
        VStack(spacing: RepitTheme.Spacing.m) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 96, height: 96)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(RepitTheme.Colors.accent.opacity(0.1))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(RepitGlass.edgeGradient, lineWidth: 1)
                    )
                Image(systemName: "lock.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(RepitTheme.Colors.accent)
            }
            Text("Hold to exit · ~1.2s")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textSecondary)
                .padding(.horizontal, RepitTheme.Spacing.m)
                .padding(.vertical, RepitTheme.Spacing.xs)
                .background(Capsule().fill(.ultraThinMaterial))
        }
        .padding(RepitTheme.Spacing.m)
        .repitGlassCard()
    }
}
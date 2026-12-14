import SwiftData
import SwiftUI

struct PaywallView: View {
    @Bindable var settings: PracticeSettings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var afterFreeSessions: Bool
    var allowsDismiss: Bool
    var onSubscribed: () -> Void
    var onDismiss: (() -> Void)?

    @State private var selectedPlan: PaywallPlan = .annual
    @State private var showMonthly = false
    @State private var busy = false
    @State private var errorMessage = ""
    private var subscription: SubscriptionService { SubscriptionService.shared }

    var body: some View {
        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()

            Circle()
                .fill(RepitGlass.glowGradient)
                .frame(width: 360, height: 360)
                .blur(radius: 50)
                .opacity(0.35)
                .offset(y: -120)

            ScrollView {
                VStack(alignment: .leading, spacing: RepitTheme.Spacing.l) {
                    if allowsDismiss, let onDismiss {
                        HStack {
                            Spacer()
                            Button("Not now", action: onDismiss)
                                .font(RepitTheme.Typography.caption)
                                .foregroundStyle(RepitTheme.Colors.textSecondary)
                        }
                    }

                    headerBlock

                    featuresCard

                    VStack(spacing: RepitTheme.Spacing.s) {
                        Text("Choose your plan")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                            .textCase(.uppercase)
                            .kerning(1.2)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(visiblePlans) { plan in
                            planButton(plan)
                        }

                        if !showMonthly {
                            Button("Other plans") { showMonthly = true }
                                .font(RepitTheme.Typography.caption)
                                .foregroundStyle(RepitTheme.Colors.textTertiary)
                                .frame(maxWidth: .infinity)
                        }
                    }

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.destructive)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(RepitTheme.Spacing.s)
                            .repitGlassCard(cornerRadius: 12)
                    }

                    #if DEBUG
                    if subscription.devMode {
                        Text("Preview mode — purchases are simulated until RevenueCat is configured.")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(Color.orange.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(RepitTheme.Spacing.s)
                            .repitGlassCard(cornerRadius: 12)
                    }
                    #endif

                    primaryCTA

                    Button("Restore purchases", action: handleRestore)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .disabled(busy)

                    legalFooter
                }
                .padding(RepitTheme.Spacing.l)
                .frame(maxWidth: 440)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
        .task {
            subscription.configureIfNeeded()
        }
    }

    private var headerBlock: some View {
        VStack(spacing: RepitTheme.Spacing.s) {
            BrandRingView(size: 44)
                .shadow(color: RepitTheme.Colors.accent.opacity(0.35), radius: 14)

            Text(copy.title)
                .font(RepitTheme.Typography.title)
                .foregroundStyle(RepitTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(paywallTitleLineLimit)
                .minimumScaleFactor(0.92)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)

            Text(copy.subtitle)
                .font(RepitTheme.Typography.caption)
                .foregroundStyle(RepitTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(paywallSubtitleLineLimit)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, RepitTheme.Spacing.xs)
    }

    private var featuresCard: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.s) {
            ForEach(RepitSubscription.paywallFeatures, id: \.self) { feature in
                Label(feature, systemImage: "checkmark")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textSecondary)
                    .labelStyle(PaywallFeatureLabelStyle())
            }
        }
        .padding(RepitTheme.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .repitGlassCard()
    }

    private var primaryCTA: some View {
        Button(action: handlePurchase) {
            Text(busy ? "Please wait…" : RepitSubscription.trialButtonTitle)
                .font(RepitTheme.Typography.body.weight(.semibold))
                .foregroundStyle(Color(red: 3 / 255, green: 7 / 255, blue: 18 / 255))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.vertical, RepitTheme.Spacing.m)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(RepitTheme.Colors.accent)
                )
                .shadow(color: RepitTheme.Colors.accent.opacity(0.45), radius: 14, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(busy)
        .opacity(busy ? 0.85 : 1)
    }

    private var legalFooter: some View {
        VStack(spacing: RepitTheme.Spacing.s) {
            Text(RepitSubscription.subscriptionLegal)
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: RepitTheme.Spacing.m) {
                Link("Privacy Policy", destination: RepitSubscription.privacyPolicyURL)
                Text("·")
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                Link("Terms of Use (EULA)", destination: RepitSubscription.termsOfUseURL)
            }
            .font(RepitTheme.Typography.labelMeta)
            .foregroundStyle(RepitTheme.Colors.accent.opacity(0.85))
            .frame(maxWidth: .infinity)
        }
        .padding(RepitTheme.Spacing.m)
        .repitGlassCard(cornerRadius: 12)
    }

    private var paywallTitleLineLimit: Int {
        dynamicTypeSize.isAccessibilitySize ? 6 : 3
    }

    private var paywallSubtitleLineLimit: Int {
        dynamicTypeSize.isAccessibilitySize ? 12 : 5
    }

    private var copy: (title: String, subtitle: String) {
        if afterFreeSessions {
            return ("Your free sessions are complete", RepitSubscription.trialAfterFreeSessionsSubtitle)
        }
        return (RepitSubscription.trialPaywallTitle, RepitSubscription.trialPaywallSubtitle)
    }

    private var visiblePlans: [PaywallPlan] {
        showMonthly ? PaywallPlan.allCases : [.annual]
    }

    private func planButton(_ plan: PaywallPlan) -> some View {
        let selected = selectedPlan == plan
        return Button {
            withAnimation(RepitTheme.Motion.springSnappy) {
                selectedPlan = plan
            }
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(plan.title)
                        .font(RepitTheme.Typography.body.weight(.semibold))
                        .foregroundStyle(RepitTheme.Colors.textPrimary)
                    Text(plan.priceLabel)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.accent)
                    Text(plan.detail)
                        .font(RepitTheme.Typography.labelMeta)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                }
                Spacer(minLength: RepitTheme.Spacing.s)
                if let badge = plan.badge {
                    Text(badge)
                        .font(.system(size: 10, weight: .semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(RepitTheme.Colors.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(RepitTheme.Colors.accent.opacity(0.2)))
                }
            }
            .padding(RepitTheme.Spacing.m)
            .contentShape(RoundedRectangle(cornerRadius: RepitGlass.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .repitGlassSelectableCard(selected: selected)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func handlePurchase() {
        guard !busy else { return }
        busy = true
        errorMessage = ""
        Task {
            let result = await subscription.purchase(
                plan: selectedPlan,
                settings: settings,
                modelContext: modelContext
            )
            busy = false
            if result.success {
                onSubscribed()
            } else if !result.userCancelled, let message = result.errorMessage {
                errorMessage = message
            }
        }
    }

    private func handleRestore() {
        guard !busy else { return }
        busy = true
        errorMessage = ""
        Task {
            let result = await subscription.restore(settings: settings, modelContext: modelContext)
            busy = false
            if result.success {
                onSubscribed()
            } else if let message = result.errorMessage {
                errorMessage = message
            }
        }
    }
}

private struct PaywallFeatureLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: RepitTheme.Spacing.s) {
            configuration.icon
                .foregroundStyle(RepitTheme.Colors.accent)
                .font(.caption.weight(.bold))
            configuration.title
        }
    }
}
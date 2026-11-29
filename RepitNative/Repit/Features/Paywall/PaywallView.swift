import SwiftData
import SwiftUI

struct PaywallView: View {
    @Bindable var settings: PracticeSettings
    @Environment(\.modelContext) private var modelContext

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

            ScrollView {
                VStack(alignment: .leading, spacing: RepitTheme.Spacing.m) {
                    if allowsDismiss, let onDismiss {
                        HStack {
                            Spacer()
                            Button("Not now", action: onDismiss)
                                .font(RepitTheme.Typography.caption)
                                .foregroundStyle(RepitTheme.Colors.textSecondary)
                        }
                    }

                    VStack(spacing: RepitTheme.Spacing.xs) {
                        Text(copy.title)
                            .font(RepitTheme.Typography.title)
                            .foregroundStyle(RepitTheme.Colors.textPrimary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        Text(copy.subtitle)
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.bottom, RepitTheme.Spacing.xs)

                    ForEach(RepitSubscription.paywallFeatures, id: \.self) { feature in
                        Label(feature, systemImage: "checkmark")
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textSecondary)
                            .labelStyle(PaywallFeatureLabelStyle())
                    }

                    ForEach(visiblePlans) { plan in
                        planButton(plan)
                    }

                    if !showMonthly {
                        Button("Other plans") { showMonthly = true }
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                            .frame(maxWidth: .infinity)
                    }

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.destructive)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }

                    if subscription.devMode {
                        Text("Preview mode — purchases are simulated until RevenueCat is configured.")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(Color.orange.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }

                    Button(action: handlePurchase) {
                        Text(busy ? "Please wait…" : RepitSubscription.trialButtonTitle)
                            .font(RepitTheme.Typography.body.weight(.semibold))
                            .foregroundStyle(Color(red: 3 / 255, green: 7 / 255, blue: 18 / 255))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, RepitTheme.Spacing.m)
                            .background(RoundedRectangle(cornerRadius: 16).fill(RepitTheme.Colors.accent))
                    }
                    .buttonStyle(.plain)
                    .disabled(busy)

                    Button("Restore purchases", action: handleRestore)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .disabled(busy)

                    Text(RepitSubscription.subscriptionLegal)
                        .font(.system(size: 11))
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .padding(.top, RepitTheme.Spacing.s)

                    HStack(spacing: RepitTheme.Spacing.m) {
                        Link("Privacy Policy", destination: RepitSubscription.privacyPolicyURL)
                        Text("·")
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                        Link("Terms of Use (EULA)", destination: RepitSubscription.termsOfUseURL)
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(RepitTheme.Colors.accent.opacity(0.85))
                    .frame(maxWidth: .infinity)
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
            selectedPlan = plan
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
                Spacer()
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
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? RepitTheme.Colors.accent.opacity(0.12) : Color.black.opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(selected ? RepitTheme.Colors.accent.opacity(0.45) : Color.white.opacity(0.08))
                    )
            )
        }
        .buttonStyle(.plain)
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
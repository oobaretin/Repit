import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var settingsList: [PracticeSettings]
    @Query(sort: \SessionRecord.completedAt, order: .reverse) private var sessionHistory: [SessionRecord]
    @State private var bootstrapError: String?
    @State private var appUnlocked = true

    private var settings: PracticeSettings? { settingsList.first }

    var body: some View {
        Group {
            if let bootstrapError {
                BootstrapErrorView(message: bootstrapError)
            } else if let settings, !settings.onboardingComplete {
                OnboardingFlowView(settings: settings)
            } else if let settings, !appUnlocked {
                UnlockWelcomeView(displayName: settings.displayName) {
                    appUnlocked = true
                }
            } else {
                TimerView(onRequestAppLock: { appUnlocked = false })
            }
        }
        .task {
            do {
                try SettingsBootstrap.ensureDefaults(modelContext: modelContext)
                if let settings {
                    await SubscriptionService.shared.sync(settings: settings, modelContext: modelContext)
                    _ = await ReminderService.sync(settings: settings)
                    syncWidgetIfPossible(settings: settings)
                }
            } catch {
                bootstrapError = error.localizedDescription
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard let settings, settings.lockOnLeave else { return }
            if phase == .background || phase == .inactive {
                appUnlocked = false
            }
        }
    }

    private func syncWidgetIfPossible(settings: PracticeSettings) {
        WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
    }
}

private struct BootstrapErrorView: View {
    let message: String

    var body: some View {
        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()
            VStack(spacing: RepitTheme.Spacing.m) {
                Text("Couldn’t load settings")
                    .font(RepitTheme.Typography.title)
                    .foregroundStyle(RepitTheme.Colors.textPrimary)
                Text(message)
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, RepitTheme.Spacing.l)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
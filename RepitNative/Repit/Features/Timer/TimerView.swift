import SwiftData
import SwiftUI

struct TimerView: View {
    var onRequestAppLock: () -> Void = {}

    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(DeepLinkRouter.self) private var deepLinkRouter

    @Query private var settingsList: [PracticeSettings]
    @Query(sort: \SessionRecord.completedAt, order: .reverse) private var sessionHistory: [SessionRecord]
    @State private var viewModel = TimerViewModel()
    @State private var showAdjustSheet = false
    @State private var showSettings = false
    @State private var showSessionComplete = false
    @State private var showPaywall = false
    @State private var trialReminderDismissed = false
    @State private var focusLocked = false

    private var settings: PracticeSettings? { settingsList.first }
    private var subscription: SubscriptionService { SubscriptionService.shared }

    private var showIdleChrome: Bool {
        viewModel.phase == .idle && viewModel.currentRep == 0 && !showSessionComplete && !focusLocked
    }

    private var currentStreak: Int {
        PracticeStats.currentStreak(from: sessionHistory)
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: focusLocked ? RepitTheme.Spacing.s : RepitTheme.Spacing.l) {
                if !focusLocked {
                    VStack(spacing: RepitTheme.Spacing.xs) {
                        if showTrialReminder {
                            TrialReminderBanner(daysLeft: subscription.trialDaysLeft ?? 0) {
                                trialReminderDismissed = true
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                        timerHeader
                        sessionBar
                    }
                    .animation(RepitTheme.Motion.preferred(reduceMotion, .smooth(duration: 0.28)), value: showTrialReminder)
                    .padding(.horizontal, RepitTheme.Spacing.m)
                    .padding(.top, RepitTheme.Spacing.s)
                }

                Spacer(minLength: 0)

                if settings == nil {
                    ProgressView()
                        .tint(RepitTheme.Colors.accent)
                } else {
                    TimerCircleView(
                        viewModel: viewModel,
                        topCaption: topCaption,
                        bottomHint: bottomHint,
                        reduceMotion: reduceMotion,
                        onTap: handleCircleTap
                    )
                    .successPulse(trigger: $viewModel.pulseSuccess)
                }

                Spacer(minLength: 0)

                if let settings, showIdleChrome {
                    VStack(spacing: RepitTheme.Spacing.s) {
                        if settings.totalSessions > 0 {
                            PracticeProgressCard(
                                totalSessions: settings.totalSessions,
                                totalReps: settings.totalReps,
                                currentStreak: currentStreak,
                                longestStreak: PracticeStats.longestStreak(from: sessionHistory),
                                repsThisWeek: PracticeStats.repsInLastDays(from: sessionHistory, days: 7),
                                onTap: { showSettings = true }
                            )
                        }

                        AdjustPracticePill(
                            summary: summaryLine(for: settings),
                            intention: settings.practiceIntention,
                            onTap: { showAdjustSheet = true }
                        )
                    }
                    .padding(.horizontal, RepitTheme.Spacing.m)
                    .padding(.bottom, RepitTheme.Spacing.l)
                }
            }

            if showSessionComplete, let settings {
                SessionCompleteView(
                    reps: viewModel.targetReps,
                    totalSessions: settings.totalSessions,
                    durationSec: viewModel.lastFinishedDurationSec,
                    practiceIntention: settings.practiceIntention,
                    currentStreak: currentStreak,
                    displayName: settings.displayName,
                    freeSessionsRemaining: SubscriptionAccess.freeSessionsRemaining(
                        totalSessions: settings.totalSessions
                    ),
                    isPremium: settings.isPremium,
                    onDismiss: {
                        showSessionComplete = false
                        viewModel.dismissAfterComplete()
                    },
                    onSameAgain: {
                        showSessionComplete = false
                        guard canStartNewSession else {
                            presentPaywall()
                            return
                        }
                        viewModel.startSamePracticeAgain()
                    }
                )
                .transition(.opacity)
            }

            if showPaywall, let settings {
                PaywallView(
                    settings: settings,
                    afterFreeSessions: SubscriptionAccess.showPostFreeSessionPaywallCopy(
                        totalSessions: settings.totalSessions,
                        everPremium: settings.everPremium,
                        isPremium: settings.isPremium
                    ),
                    allowsDismiss: true,
                    onSubscribed: {
                        showPaywall = false
                        Task {
                            await subscription.sync(settings: settings, modelContext: modelContext)
                        }
                    },
                    onDismiss: { showPaywall = false }
                )
                .transition(.opacity)
                .zIndex(20)
            }

            if focusLocked {
                FocusLockOverlayView {
                    focusLocked = false
                }
                .zIndex(15)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            tryConsumeWidgetAutoStart()
            viewModel.settings = settings
            viewModel.onSessionFinished = { snapshot in
                guard let settings else { return }
                SessionStore.recordCompletion(
                    snapshot: snapshot,
                    settings: settings,
                    modelContext: modelContext
                )
                focusLocked = false
                showSessionComplete = true
                WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
            }
        }
        .onChange(of: settingsList.first?.persistentModelID) { _, _ in
            viewModel.settings = settings
        }
        .onChange(of: settings?.targetReps) { _, _ in
            viewModel.settings = settings
            if let settings {
                WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
            }
        }
        .onChange(of: settings?.intervalSeconds) { _, _ in
            viewModel.settings = settings
            if let settings {
                WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background || phase == .inactive {
                viewModel.pauseForBackground()
            }
        }
        .onChange(of: sessionHistory.count) { _, _ in
            if let settings {
                WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
            }
        }
        .onChange(of: settings?.tickSoundRaw) { _, _ in
            if let settings {
                WidgetDataStore.sync(settings: settings, sessionHistory: sessionHistory)
            }
        }
        .onChange(of: deepLinkRouter.pendingAutoStart) { _, pending in
            if pending { tryConsumeWidgetAutoStart() }
        }
        .onChange(of: viewModel.phase) { _, phase in
            guard let settings else { return }
            switch phase {
            case .running:
                if settings.autoFocusLock {
                    focusLocked = true
                }
            case .idle, .finished:
                focusLocked = false
            case .paused:
                break
            }
        }
        .sheet(isPresented: Binding(
            get: { showAdjustSheet && !focusLocked },
            set: { showAdjustSheet = $0 }
        )) {
            if let settings {
                PracticeAdjustSheet(
                    settings: settings,
                    isSessionActive: viewModel.isSessionActive,
                    onOpenAllSettings: {
                        showAdjustSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            showSettings = true
                        }
                    }
                )
            }
        }
        .sheet(isPresented: Binding(
            get: { showSettings && !focusLocked },
            set: { showSettings = $0 }
        )) {
            if let settings {
                SettingsView(settings: settings, onLockNow: {
                    showSettings = false
                    onRequestAppLock()
                })
            }
        }
    }

    private var timerHeader: some View {
        HStack(spacing: RepitTheme.Spacing.xs) {
            BrandRingView(size: 28)
            Text("Repit")
                .font(RepitTheme.Typography.caption.weight(.semibold))
                .foregroundStyle(RepitTheme.Colors.textSecondary)
            Spacer()
            if !focusLocked, viewModel.isSessionActive || viewModel.phase == .idle || viewModel.phase == .paused {
                Button(action: headerTrailingAction) {
                    Image(systemName: headerTrailingSymbol)
                        .font(.body.weight(.medium))
                        .foregroundStyle(headerTrailingTint)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: RepitTheme.Spacing.minTouchTarget, height: RepitTheme.Spacing.minTouchTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(headerTrailingAccessibilityLabel)
                .animation(RepitTheme.Motion.preferred(reduceMotion, RepitTheme.Motion.springSnappy), value: viewModel.isSessionActive)
            }
        }
    }

    private var headerTrailingSymbol: String {
        viewModel.isSessionActive ? "lock.fill" : "gearshape"
    }

    private var headerTrailingTint: Color {
        viewModel.isSessionActive ? RepitTheme.Colors.accent : RepitTheme.Colors.textSecondary
    }

    private var headerTrailingAccessibilityLabel: String {
        viewModel.isSessionActive ? "Enter practice mode" : "Settings"
    }

    private func headerTrailingAction() {
        if viewModel.isSessionActive {
            focusLocked = true
        } else {
            showSettings = true
        }
    }

    private var sessionBar: some View {
        Group {
            if viewModel.phase == .paused {
                HStack {
                    Text(summaryLine)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textSecondary)
                    Spacer()
                    Button("Restart") {
                        viewModel.restartFromPaused()
                    }
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.accent)
                }
                .padding(.vertical, RepitTheme.Spacing.xs)
            }
        }
        .frame(minHeight: 32, alignment: .leading)
    }

    private var summaryLine: String {
        guard let settings else { return "" }
        return summaryLine(for: settings)
    }

    private func summaryLine(for settings: PracticeSettings) -> String {
        "\(settings.targetReps) reps · \(String(format: "%.1f", settings.intervalSeconds))s · \(settings.tickSound.rawValue)"
    }

    private var topCaption: String {
        viewModel.phase == .idle && viewModel.currentRep == 0 ? "Tap to begin" : ""
    }

    private var bottomHint: String {
        if viewModel.phase == .idle && viewModel.currentRep == 0 { return "" }
        return viewModel.hint
    }

    private var canStartNewSession: Bool {
        settings?.canStartNewSession ?? true
    }

    private var showTrialReminder: Bool {
        guard !focusLocked else { return false }
        guard let settings, settings.isPremium, !trialReminderDismissed else { return false }
        guard let days = subscription.trialDaysLeft else { return false }
        return days > 0 && days <= 2
    }

    private func handleCircleTap() {
        if focusLocked { return }
        if viewModel.phase == .idle && viewModel.currentRep == 0 {
            guard canStartNewSession else {
                presentPaywall()
                return
            }
        }
        viewModel.handleCircleTap()
    }

    private func presentPaywall() {
        showPaywall = true
    }

    private func tryConsumeWidgetAutoStart() {
        guard deepLinkRouter.pendingAutoStart else { return }
        guard viewModel.phase == .idle, viewModel.currentRep == 0 else { return }
        deepLinkRouter.pendingAutoStart = false
        guard canStartNewSession else {
            presentPaywall()
            return
        }
        viewModel.handleCircleTap()
    }
}

#Preview {
    TimerView()
        .modelContainer(for: [PracticeSettings.self, SessionRecord.self], inMemory: true)
}
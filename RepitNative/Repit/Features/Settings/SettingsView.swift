import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \SessionRecord.completedAt, order: .reverse) private var recentSessions: [SessionRecord]

    @Bindable var settings: PracticeSettings
    var onLockNow: (() -> Void)?

    @State private var reminderStatusMessage = ""
    @State private var historyReveal = false

    private static let historyDisplayLimit = 20
    private static let historyStaggerStep: Double = 0.04

    var body: some View {
        NavigationStack {
            ZStack {
                RepitTheme.Colors.background.ignoresSafeArea()

                Circle()
                    .fill(RepitGlass.glowGradient)
                    .frame(width: 280, height: 280)
                    .blur(radius: 40)
                    .opacity(0.22)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .offset(y: -60)

                Form {
                    Section {
                        if recentSessions.isEmpty {
                            Text("No sessions recorded yet")
                                .foregroundStyle(RepitTheme.Colors.textTertiary)
                                .repitGlassFormSurface()
                        } else {
                            ForEach(Array(recentSessions.prefix(Self.historyDisplayLimit).enumerated()), id: \.element.id) { index, session in
                                sessionHistoryRow(session)
                                    .repitGlassFormSurface()
                                    .opacity(historyReveal ? 1 : 0)
                                    .offset(y: historyReveal ? 0 : 6)
                                    .animation(
                                        RepitTheme.Motion.preferred(
                                            reduceMotion,
                                            .smooth(duration: 0.3).delay(Double(index) * Self.historyStaggerStep)
                                        ),
                                        value: historyReveal
                                    )
                            }
                        }
                    } header: {
                        settingsSectionHeader("Recent sessions")
                    } footer: {
                        Text("Day streak uses consecutive calendar days with at least one completed session.")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    }

                    Section {
                        TextField("Mantra or intention", text: $settings.practiceIntention)
                            .textInputAutocapitalization(.sentences)
                            .onChange(of: settings.practiceIntention) { _, newValue in
                                settings.practiceIntention = PracticeIntention.normalize(newValue)
                                persist()
                            }
                            .repitGlassFormSurface()

                        Text("Optional — shown during practice")
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                            .listRowBackground(Color.clear)
                    } header: {
                        settingsSectionHeader("Practice")
                    }

                    Section {
                        Toggle("Haptic feedback", isOn: $settings.hapticsEnabled)
                            .onChange(of: settings.hapticsEnabled) { _, _ in persist() }
                            .repitGlassFormSurface()
                    } header: {
                        settingsSectionHeader("Feedback")
                    }

                    Section {
                        Toggle("Practice mode on start", isOn: $settings.autoFocusLock)
                            .onChange(of: settings.autoFocusLock) { _, _ in persist() }
                            .repitGlassFormSurface()
                        Toggle("Lock when leaving app", isOn: $settings.lockOnLeave)
                            .onChange(of: settings.lockOnLeave) { _, _ in persist() }
                            .repitGlassFormSurface()
                        Text("Practice mode hides controls while the timer runs. Lock when leaving app requires unlock when you return.")
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                            .listRowBackground(Color.clear)
                    } header: {
                        settingsSectionHeader("Focus & security")
                    }

                    Section {
                        Toggle("Practice reminder", isOn: $settings.reminderEnabled)
                            .onChange(of: settings.reminderEnabled) { _, _ in
                                persist()
                                Task { await syncReminder() }
                            }
                            .repitGlassFormSurface()

                        if settings.reminderEnabled {
                            DatePicker(
                                "Reminder time",
                                selection: reminderTimeBinding,
                                displayedComponents: .hourAndMinute
                            )
                            .datePickerStyle(.compact)
                            .repitGlassFormSurface()
                        }

                        if !reminderStatusMessage.isEmpty {
                            Text(reminderStatusMessage)
                                .font(RepitTheme.Typography.labelMeta)
                                .foregroundStyle(
                                    reminderStatusMessage.contains("Allow")
                                        ? RepitTheme.Colors.destructive
                                        : RepitTheme.Colors.textTertiary
                                )
                                .repitGlassFormSurface()
                        }
                    } header: {
                        settingsSectionHeader("Daily reminder")
                    } footer: {
                        Text("Gentle nudge at the same time each day")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    }

                    Section {
                        if settings.isPremium {
                            Text("Premium active")
                                .foregroundStyle(RepitTheme.Colors.accent)
                                .repitGlassFormSurface()
                        }
                        Button("Restore purchases") {
                            Task {
                                _ = await SubscriptionService.shared.restore(
                                    settings: settings,
                                    modelContext: modelContext
                                )
                            }
                        }
                        .repitGlassFormSurface()
                    } header: {
                        settingsSectionHeader("Subscription")
                    }

                    if let onLockNow {
                        Section {
                            Button("Lock now", role: .destructive, action: onLockNow)
                                .repitGlassFormSurface()
                            Text("Require Face ID or tap to unlock before using Repit again.")
                                .font(RepitTheme.Typography.labelMeta)
                                .foregroundStyle(RepitTheme.Colors.textTertiary)
                                .listRowBackground(Color.clear)
                        } header: {
                            settingsSectionHeader("Security")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listSectionSpacing(RepitTheme.Spacing.m)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .task {
                let result = await ReminderService.sync(settings: settings)
                reminderStatusMessage = result.message
            }
            .onAppear {
                if reduceMotion {
                    historyReveal = true
                } else {
                    historyReveal = false
                    withAnimation {
                        historyReveal = true
                    }
                }
            }
            .onDisappear {
                historyReveal = false
            }
        }
        .preferredColorScheme(.dark)
    }

    private func settingsSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(RepitTheme.Typography.labelMeta)
            .foregroundStyle(RepitTheme.Colors.textTertiary)
            .textCase(.uppercase)
            .kerning(1.1)
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding(
            get: {
                var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
                components.hour = settings.reminderHour
                components.minute = settings.reminderMinute
                return Calendar.current.date(from: components) ?? .now
            },
            set: { newValue in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                settings.reminderHour = parts.hour ?? 8
                settings.reminderMinute = parts.minute ?? 0
                persist()
                Task { await syncReminder() }
            }
        )
    }

    private func persist() {
        SettingsStore.save(modelContext)
    }

    private func syncReminder() async {
        let result = await ReminderService.sync(settings: settings)
        reminderStatusMessage = result.message
        persist()
    }

    @ViewBuilder
    private func sessionHistoryRow(_ session: SessionRecord) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(session.completedAt.formatted(date: .abbreviated, time: .shortened))
                .font(RepitTheme.Typography.body)
            Text(historyDetail(for: session))
                .font(RepitTheme.Typography.caption)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
        }
        .accessibilityElement(children: .combine)
    }

    private func historyDetail(for session: SessionRecord) -> String {
        let reps = session.reps == 1 ? "1 rep" : "\(session.reps) reps"
        let interval = String(format: "%.1fs", session.intervalSeconds)
        if let durationSec = session.durationSec, durationSec > 0 {
            return "\(reps) · \(interval) · \(FormatDuration.string(seconds: Double(durationSec)))"
        }
        return "\(reps) · \(interval) · \(session.tickSound.rawValue)"
    }
}
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \SessionRecord.completedAt, order: .reverse) private var recentSessions: [SessionRecord]

    @Bindable var settings: PracticeSettings
    var onLockNow: (() -> Void)?

    @State private var reminderStatusMessage = ""

    private static let historyDisplayLimit = 20

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if recentSessions.isEmpty {
                        Text("No sessions recorded yet")
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    } else {
                        ForEach(Array(recentSessions.prefix(Self.historyDisplayLimit)), id: \.id) { session in
                            sessionHistoryRow(session)
                        }
                    }
                } header: {
                    Text("Recent sessions")
                } footer: {
                    Text("Day streak uses consecutive calendar days with at least one completed session.")
                        .font(RepitTheme.Typography.labelMeta)
                }

                Section("Practice") {
                    TextField("Mantra or intention", text: $settings.practiceIntention)
                        .textInputAutocapitalization(.sentences)
                        .onChange(of: settings.practiceIntention) { _, newValue in
                            settings.practiceIntention = PracticeIntention.normalize(newValue)
                            persist()
                        }

                    Text("Optional — shown during practice")
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .listRowBackground(Color.clear)
                }

                Section("Feedback") {
                    Toggle("Haptic feedback", isOn: $settings.hapticsEnabled)
                        .onChange(of: settings.hapticsEnabled) { _, _ in persist() }
                }

                Section("Focus & security") {
                    Toggle("Practice mode on start", isOn: $settings.autoFocusLock)
                        .onChange(of: settings.autoFocusLock) { _, _ in persist() }
                    Toggle("Lock when leaving app", isOn: $settings.lockOnLeave)
                        .onChange(of: settings.lockOnLeave) { _, _ in persist() }
                    Text("Practice mode hides controls while the timer runs. Lock when leaving app requires unlock when you return.")
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                }

                Section("Daily reminder") {
                    Toggle("Practice reminder", isOn: $settings.reminderEnabled)
                        .onChange(of: settings.reminderEnabled) { _, _ in
                            persist()
                            Task { await syncReminder() }
                        }

                    Text("Gentle nudge at the same time each day")
                        .font(RepitTheme.Typography.labelMeta)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)

                    if settings.reminderEnabled {
                        DatePicker(
                            "Reminder time",
                            selection: reminderTimeBinding,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                    }

                    if !reminderStatusMessage.isEmpty {
                        Text(reminderStatusMessage)
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(
                                reminderStatusMessage.contains("Allow")
                                    ? RepitTheme.Colors.destructive
                                    : RepitTheme.Colors.textTertiary
                            )
                    }
                }

                Section("Subscription") {
                    if settings.isPremium {
                        Text("Premium active")
                            .foregroundStyle(RepitTheme.Colors.accent)
                    }
                    Button("Restore purchases") {
                        Task {
                            _ = await SubscriptionService.shared.restore(
                                settings: settings,
                                modelContext: modelContext
                            )
                        }
                    }
                }

                if let onLockNow {
                    Section {
                        Button("Lock now", role: .destructive, action: onLockNow)
                        Text("Require Face ID or tap to unlock before using Repit again.")
                            .font(RepitTheme.Typography.labelMeta)
                            .foregroundStyle(RepitTheme.Colors.textTertiary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(RepitTheme.Colors.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                let result = await ReminderService.sync(settings: settings)
                reminderStatusMessage = result.message
            }
        }
        .preferredColorScheme(.dark)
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
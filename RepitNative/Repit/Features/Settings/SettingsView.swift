import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var settings: PracticeSettings
    var onLockNow: (() -> Void)?

    @State private var reminderStatusMessage = ""

    var body: some View {
        NavigationStack {
            Form {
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
}
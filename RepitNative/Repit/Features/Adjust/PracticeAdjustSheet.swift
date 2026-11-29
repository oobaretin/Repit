import SwiftData
import SwiftUI

struct PracticeAdjustSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var settings: PracticeSettings
    let isSessionActive: Bool
    var onOpenAllSettings: () -> Void
    var onPreviewSound: (TickSound) -> Void

    private var estimatedSeconds: Double {
        guard settings.targetReps > 0 else { return 0 }
        return Double(settings.targetReps) * settings.intervalSeconds
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: RepitTheme.Spacing.l) {
                    if isSessionActive {
                        Text("Session in progress — rep count and interval are locked until you finish or restart.")
                            .font(RepitTheme.Typography.caption)
                            .foregroundStyle(Color.orange.opacity(0.9))
                            .padding(RepitTheme.Spacing.s)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color.orange.opacity(0.12))
                            )
                    }

                    targetRepsSection
                    intervalSection
                    soundSection
                    hapticsSection

                    Button {
                        dismiss()
                        onOpenAllSettings()
                    } label: {
                        Text("All settings — history, presets & security")
                            .font(RepitTheme.Typography.body)
                            .frame(maxWidth: .infinity, minHeight: RepitTheme.Spacing.minTouchTarget)
                    }
                    .buttonStyle(.bordered)
                    .tint(RepitTheme.Colors.textSecondary)
                }
                .padding(RepitTheme.Spacing.m)
            }
            .background(RepitTheme.Colors.background)
            .navigationTitle("Adjust practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(RepitTheme.Colors.accent)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }

    private var targetRepsSection: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            Text("Target reps")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .textCase(.uppercase)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(RepPresets.values, id: \.self) { preset in
                    presetButton(preset)
                }
            }

            HStack {
                Text("Custom")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textSecondary)
                Spacer()
                Stepper(value: $settings.targetReps, in: 0...1_000_000, step: 1) {
                    Text("\(settings.targetReps)")
                        .font(RepitTheme.Typography.body)
                        .monospacedDigit()
                }
                .disabled(isSessionActive)
            }
            .onChange(of: settings.targetReps) { _, _ in persist() }
        }
    }

    private func presetButton(_ preset: Int) -> some View {
        let selected = settings.targetReps == preset
        return Button {
            settings.targetReps = preset
            persist()
            if settings.hapticsEnabled { HapticFeedback.light() }
        } label: {
            Text(RepPresets.label(for: preset))
                .font(RepitTheme.Typography.body)
                .frame(maxWidth: .infinity, minHeight: RepitTheme.Spacing.minTouchTarget)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(selected ? RepitTheme.Colors.accent.opacity(0.2) : RepitTheme.Colors.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(selected ? RepitTheme.Colors.accent : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .foregroundStyle(selected ? RepitTheme.Colors.accent : RepitTheme.Colors.textSecondary)
        .disabled(isSessionActive)
    }

    private var intervalSection: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            HStack {
                Text("Interval")
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                    .textCase(.uppercase)
                Spacer()
                Text("\(settings.intervalSeconds, specifier: "%.1f")s")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.accent)
                    .padding(.horizontal, RepitTheme.Spacing.s)
                    .padding(.vertical, RepitTheme.Spacing.xxs)
                    .background(Capsule().fill(RepitTheme.Colors.accent.opacity(0.15)))
            }

            Slider(
                value: $settings.intervalSeconds,
                in: 0.5...10,
                step: 0.1
            ) {
                Text("Interval")
            }
            .disabled(isSessionActive)
            .onChange(of: settings.intervalSeconds) { _, _ in persist() }

            if settings.targetReps > 0 {
                Text("~\(FormatDuration.string(seconds: estimatedSeconds)) per session")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
            }
        }
    }

    private var soundSection: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            Text("Tick sound")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .textCase(.uppercase)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(TickSound.allCases) { sound in
                    soundButton(sound)
                }
            }
        }
    }

    private func soundButton(_ sound: TickSound) -> some View {
        let selected = settings.tickSound == sound
        return Button {
            settings.tickSound = sound
            persist()
            onPreviewSound(sound)
            if settings.hapticsEnabled { HapticFeedback.light() }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(sound.rawValue)
                    .font(RepitTheme.Typography.body)
                Text(sound.hint)
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(RepitTheme.Spacing.s)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(selected ? RepitTheme.Colors.accent.opacity(0.15) : RepitTheme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selected ? RepitTheme.Colors.accent.opacity(0.5) : Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .foregroundStyle(selected ? RepitTheme.Colors.accent : RepitTheme.Colors.textSecondary)
    }

    private var hapticsSection: some View {
        Toggle(isOn: $settings.hapticsEnabled) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Haptic feedback")
                    .font(RepitTheme.Typography.body)
                Text("Gentle tap each rep")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
            }
        }
        .tint(RepitTheme.Colors.accent)
        .onChange(of: settings.hapticsEnabled) { _, _ in persist() }
    }

    private func persist() {
        SettingsStore.save(modelContext)
    }
}
import SwiftData
import SwiftUI

struct PracticeAdjustSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var settings: PracticeSettings
    let isSessionActive: Bool
    var onOpenAllSettings: () -> Void

    private var estimatedSeconds: Double {
        guard settings.targetReps > 0 else { return 0 }
        return Double(settings.targetReps) * settings.intervalSeconds
    }

    private var chipCorner: CGFloat { RepitGlass.insetCornerRadius(padding: RepitTheme.Spacing.xs) }

    var body: some View {
        NavigationStack {
            ZStack {
                RepitTheme.Colors.background.ignoresSafeArea()

                Circle()
                    .fill(RepitGlass.glowGradient)
                    .frame(width: 260, height: 260)
                    .blur(radius: 40)
                    .opacity(0.2)
                    .offset(y: -120)

                ScrollView {
                    VStack(alignment: .leading, spacing: RepitTheme.Spacing.m) {
                        if isSessionActive {
                            Text("Session in progress — rep count and interval are locked until you finish or restart.")
                                .font(RepitTheme.Typography.caption)
                                .foregroundStyle(Color.orange.opacity(0.9))
                                .padding(RepitTheme.Spacing.s)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .repitGlassCard(cornerRadius: RepitGlass.insetCornerRadius())
                        }

                        glassSection { targetRepsSection }
                        glassSection { intervalSection }
                        glassSection { hapticsSection }

                        Button {
                            dismiss()
                            onOpenAllSettings()
                        } label: {
                            Text("Reminder, lock & subscription…")
                                .font(RepitTheme.Typography.body)
                                .frame(maxWidth: .infinity, minHeight: RepitTheme.Spacing.minTouchTarget)
                        }
                        .buttonStyle(.bordered)
                        .tint(RepitTheme.Colors.textSecondary)
                    }
                    .padding(RepitTheme.Spacing.m)
                }
            }
            .navigationTitle("Adjust practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(RepitTheme.Colors.accent)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }

    private func glassSection<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(RepitTheme.Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .repitGlassCard()
    }

    private var targetRepsSection: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            Text("Target reps")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
                .textCase(.uppercase)
                .kerning(1.1)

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
                .contentShape(RoundedRectangle(cornerRadius: chipCorner, style: .continuous))
        }
        .buttonStyle(.plain)
        .foregroundStyle(selected ? RepitTheme.Colors.accent : RepitTheme.Colors.textSecondary)
        .repitGlassSelectableCard(selected: selected, cornerRadius: chipCorner)
        .disabled(isSessionActive)
    }

    private var intervalSection: some View {
        VStack(alignment: .leading, spacing: RepitTheme.Spacing.xs) {
            HStack {
                Text("Interval")
                    .font(RepitTheme.Typography.labelMeta)
                    .foregroundStyle(RepitTheme.Colors.textTertiary)
                    .textCase(.uppercase)
                    .kerning(1.1)
                Spacer()
                Text("\(settings.intervalSeconds, specifier: "%.1f")s")
                    .font(RepitTheme.Typography.caption)
                    .foregroundStyle(RepitTheme.Colors.accent)
                    .monospacedDigit()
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
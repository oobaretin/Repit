import SwiftUI
import SwiftData

/// Step 0 placeholder — replaced by timer feature in Step 1.
struct ContentView: View {
    @Query private var settingsList: [PracticeSettings]
    @State private var successPulse = false

    private var settings: PracticeSettings? { settingsList.first }

    var body: some View {
        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: RepitTheme.Spacing.l) {
                Spacer()

                VStack(spacing: RepitTheme.Spacing.s) {
                    Text("Repit")
                        .font(RepitTheme.Typography.largeTitle)
                        .foregroundStyle(RepitTheme.Colors.accentMuted)

                    Text("Native · Step 0")
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.textTertiary)
                        .textCase(.uppercase)
                        .kerning(2)
                }
                .successPulse(trigger: $successPulse)
                .accessibilityAddTraits(.isHeader)

                if let settings {
                    Text("\(settings.targetReps) reps · \(settings.intervalSeconds, format: .number.precision(.fractionLength(1)))s")
                        .font(RepitTheme.Typography.body)
                        .foregroundStyle(RepitTheme.Colors.textSecondary)
                } else {
                    ProgressView()
                        .tint(RepitTheme.Colors.accent)
                }

                Spacer()

                Button {
                    successPulse.toggle()
                } label: {
                    Text("Test pulse + haptic")
                        .font(RepitTheme.Typography.body)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: RepitTheme.Spacing.minTouchTarget)
                }
                .buttonStyle(.borderedProminent)
                .tint(RepitTheme.Colors.accent)
                .padding(.horizontal, RepitTheme.Spacing.m)
                .padding(.bottom, RepitTheme.Spacing.l)
                .sensoryFeedback(.impact(weight: .light), trigger: successPulse)
                .accessibilityHint("Plays a short success animation and haptic")
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: PracticeSettings.self, inMemory: true)
}
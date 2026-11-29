import SwiftUI

/// Auto-plays five reps, then idles (parity with web demo, without Flower of Life).
struct OnboardingRhythmDemoView: View {
    private let targetReps = 5
    private let interval: TimeInterval = 1.2

    @State private var currentRep = 0
    @State private var phaseProgress: Double = 0
    @State private var demoFinished = false
    @State private var audio = TickSoundPlayer()
    @State private var demoTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                OnboardingMiniCircle(
                    progress: 0.35,
                    count: 2,
                    topLabel: "3 remaining",
                    isButton: false
                )
                .padding(.bottom, RepitTheme.Spacing.l)
            } else {
                OnboardingMiniCircle(
                    progress: ringProgress,
                    count: displayRep,
                    topLabel: remainingLabel,
                    isButton: false
                )
                .padding(.bottom, RepitTheme.Spacing.l)
                .onAppear { startDemo() }
                .onDisappear {
                    demoTask?.cancel()
                    demoTask = nil
                    demoFinished = true
                }
            }
        }
    }

    private var displayRep: Int {
        min(currentRep, targetReps)
    }

    private var ringProgress: Double {
        let repBase = Double(min(currentRep, targetReps))
        let fraction = demoFinished
            ? 1.0
            : min(1, (repBase + phaseProgress) / Double(targetReps))
        return fraction
    }

    private var remainingLabel: String {
        let remaining = max(0, targetReps - currentRep)
        if currentRep >= targetReps { return "Complete" }
        return remaining > 0 ? "\(remaining) remaining" : "Complete"
    }

    private func startDemo() {
        audio.prepare()
        phaseProgress = 0
        currentRep = 0
        demoFinished = false
        demoTask?.cancel()
        demoTask = Task { @MainActor in
            for rep in 0 ..< targetReps {
                let tickStart = Date()
                while !Task.isCancelled {
                    let elapsed = Date().timeIntervalSince(tickStart)
                    phaseProgress = min(0.999, elapsed / interval)
                    if elapsed >= interval { break }
                    try? await Task.sleep(for: .milliseconds(16))
                }
                guard !Task.isCancelled else { return }

                currentRep = rep + 1
                phaseProgress = 0
                audio.play(.crystal)
                HapticFeedback.light()
            }
            demoFinished = true
        }
    }
}
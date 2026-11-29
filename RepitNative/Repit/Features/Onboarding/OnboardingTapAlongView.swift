import SwiftUI

struct OnboardingTapAlongView: View {
    private let tapTarget = 3
    private let repDuration: TimeInterval = 1.2

    var onComplete: () -> Void

    @State private var rep = 0
    @State private var animating = false
    @State private var phaseProgress: Double = 0
    @State private var didComplete = false
    @State private var audio = TickSoundPlayer()
    @State private var tapTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: RepitTheme.Spacing.s) {
            OnboardingMiniCircle(
                progress: ringProgress,
                count: rep,
                topLabel: tapLabel,
                isButton: true,
                action: handleTap
            )
            .disabled(animating || rep >= tapTarget)

            Text("Tap the circle \(tapTarget) times — just like practice")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textTertiary)
        }
        .padding(.bottom, RepitTheme.Spacing.s)
        .onAppear { audio.prepare() }
        .onDisappear {
            tapTask?.cancel()
            tapTask = nil
        }
    }

    private var ringProgress: Double {
        guard tapTarget > 0 else { return 0 }
        let base = Double(rep)
        let fraction = min(1, (base + (animating ? phaseProgress : 0)) / Double(tapTarget))
        return fraction
    }

    private var tapLabel: String {
        if rep >= tapTarget { return "Nice rhythm" }
        if rep == 0 { return "Tap to begin" }
        let remaining = tapTarget - rep
        return "\(remaining) more tap\(remaining == 1 ? "" : "s")"
    }

    private func handleTap() {
        guard !animating, rep < tapTarget else { return }

        animating = true
        let startRep = rep
        audio.play(.crystal)
        HapticFeedback.light()

        tapTask?.cancel()
        tapTask = Task { @MainActor in
            let tickStart = Date()
            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(tickStart)
                phaseProgress = min(0.999, elapsed / repDuration)
                if elapsed >= repDuration { break }
                try? await Task.sleep(for: .milliseconds(16))
            }
            guard !Task.isCancelled else { return }

            rep = startRep + 1
            animating = false
            phaseProgress = 0

            if rep >= tapTarget, !didComplete {
                didComplete = true
                onComplete()
            }
        }
    }
}
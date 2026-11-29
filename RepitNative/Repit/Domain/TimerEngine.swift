import Foundation

/// Schedules repetition ticks. Mirrors `useMeditationTimer` (min 0.1s interval).
@MainActor
final class TimerEngine {
    var onTick: (() -> Void)?
    var onComplete: (() -> Void)?

    private var tickTask: Task<Void, Never>?

    func startTicking(
        intervalSeconds: Double,
        targetReps: Int,
        currentRep: @escaping () -> Int
    ) {
        stopTicking()

        let delayNs = UInt64(max(intervalSeconds, 0.1) * 1_000_000_000)

        tickTask = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: delayNs)
                guard !Task.isCancelled else { return }

                let nextRep = currentRep() + 1
                if targetReps > 0, nextRep >= targetReps {
                    onComplete?()
                    return
                }
                onTick?()
            }
        }
    }

    func stopTicking() {
        tickTask?.cancel()
        tickTask = nil
    }
}
import Foundation
import Observation
import UIKit

@Observable
@MainActor
final class TimerViewModel {
    private(set) var phase: SessionPhase = .idle
    private(set) var currentRep: Int = 0
    var pulseSuccess = false

    var settings: PracticeSettings? {
        didSet { syncIdleTimer() }
    }

    var onSessionFinished: ((SessionFinishedSnapshot) -> Void)?

    private let engine = TimerEngine()
    private let audio = TickSoundPlayer()
    private var sessionStartedAt: Date?
    private(set) var lastFinishedDurationSec: Int?

    init() {
        engine.onTick = { [weak self] in
            self?.handleTick()
        }
        engine.onComplete = { [weak self] in
            self?.completeSession()
        }
    }

    var targetReps: Int { settings?.targetReps ?? 108 }
    var intervalSeconds: Double { settings?.intervalSeconds ?? 1.5 }

    var isSessionActive: Bool {
        phase == .running || phase == .paused
    }

    var progressFraction: Double {
        guard targetReps > 0 else { return 0 }
        return min(1, Double(currentRep) / Double(targetReps))
    }

    var centerTitle: String {
        switch phase {
        case .finished:
            return "Done"
        case .idle where currentRep == 0:
            return targetReps > 0 ? "\(targetReps)" : "0"
        default:
            return "\(currentRep)"
        }
    }

    var hint: String {
        switch phase {
        case .idle where currentRep == 0:
            return "Tap to begin"
        case .running:
            return "Tap to pause"
        case .paused:
            return "Tap to resume"
        case .finished:
            return "Tap to reset"
        default:
            return "Tap to begin"
        }
    }

    func handleCircleTap() {
        switch phase {
        case .idle:
            startSession()
        case .running:
            pauseSession()
        case .paused:
            resumeSession()
        case .finished:
            resetSession()
        }
    }

    func pauseForBackground() {
        guard phase == .running else { return }
        pauseSession()
    }

    func restartFromPaused() {
        engine.stopTicking()
        phase = .idle
        currentRep = 0
        sessionStartedAt = nil
        if settings?.hapticsEnabled == true {
            HapticFeedback.medium()
        }
        syncIdleTimer()
    }

    func dismissAfterComplete() {
        resetSession()
    }

    func startSamePracticeAgain() {
        resetSession()
        startSession()
    }

    private func startSession() {
        guard let settings else { return }
        sessionStartedAt = Date()
        audio.prepare()
        if settings.hapticsEnabled {
            HapticFeedback.medium()
        }
        audio.play(settings.tickSound)
        phase = .running
        currentRep = 0
        engine.startTicking(
            intervalSeconds: settings.intervalSeconds,
            targetReps: settings.targetReps,
            currentRep: { [weak self] in self?.currentRep ?? 0 }
        )
        syncIdleTimer()
    }

    private func pauseSession() {
        engine.stopTicking()
        phase = .paused
        if settings?.hapticsEnabled == true {
            HapticFeedback.medium()
        }
        syncIdleTimer()
    }

    private func resumeSession() {
        guard let settings else { return }
        phase = .running
        if settings.hapticsEnabled {
            HapticFeedback.medium()
        }
        engine.startTicking(
            intervalSeconds: settings.intervalSeconds,
            targetReps: settings.targetReps,
            currentRep: { [weak self] in self?.currentRep ?? 0 }
        )
        syncIdleTimer()
    }

    private func resetSession() {
        engine.stopTicking()
        phase = .idle
        currentRep = 0
        sessionStartedAt = nil
        lastFinishedDurationSec = nil
        if settings?.hapticsEnabled == true {
            HapticFeedback.light()
        }
        syncIdleTimer()
    }

    private func handleTick() {
        guard let settings else { return }
        currentRep += 1
        audio.play(settings.tickSound)
        if settings.hapticsEnabled {
            HapticFeedback.light()
        }
    }

    private func completeSession() {
        engine.stopTicking()
        phase = .finished
        currentRep = targetReps
        pulseSuccess = true

        var durationSec: Int?
        if let start = sessionStartedAt {
            durationSec = max(1, Int(Date().timeIntervalSince(start).rounded()))
        }
        lastFinishedDurationSec = durationSec
        sessionStartedAt = nil

        if let settings {
            onSessionFinished?(
                SessionFinishedSnapshot(
                    reps: settings.targetReps,
                    intervalSeconds: settings.intervalSeconds,
                    tickSound: settings.tickSound,
                    durationSec: durationSec
                )
            )
        }

        if settings?.hapticsEnabled == true {
            HapticFeedback.success()
        }
        if settings?.tickSound.isAudible == true {
            audio.play(settings!.tickSound)
        }
        syncIdleTimer()
    }

    private func syncIdleTimer() {
        UIApplication.shared.isIdleTimerDisabled = (phase == .running)
    }
}
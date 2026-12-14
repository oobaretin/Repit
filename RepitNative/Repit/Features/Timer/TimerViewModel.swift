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

    /// Start of the current rep interval (for smooth ring motion).
    private var intervalAnchor: Date?
    private var pausedIntervalFraction: Double = 0
    private(set) var repTickSignal: UInt = 0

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

    /// Ring progress including smooth motion within the current interval (`date` from `TimelineView`).
    func continuousProgress(at date: Date = .now) -> Double {
        guard targetReps > 0 else { return 0 }
        switch phase {
        case .finished:
            return 1
        case .running:
            let elapsed = date.timeIntervalSince(intervalAnchor ?? date)
            let partial = min(1, max(0, elapsed / max(intervalSeconds, 0.1)))
            return min(1, (Double(currentRep) + partial) / Double(targetReps))
        case .paused:
            return min(1, (Double(currentRep) + pausedIntervalFraction) / Double(targetReps))
        case .idle:
            return currentRep == 0 ? 0 : progressFraction
        }
    }

    /// 0…1 glow intensity while running (breathes through each interval).
    func glowIntensity(at date: Date = .now) -> Double {
        let progress = continuousProgress(at: date)
        let goalGradient = progress >= 0.85 ? ((progress - 0.85) / 0.15) * 0.35 : 0

        switch phase {
        case .running:
            let elapsed = date.timeIntervalSince(intervalAnchor ?? date)
            let t = min(1, max(0, elapsed / max(intervalSeconds, 0.1)))
            let breath = 0.4 + 0.6 * sin(t * .pi)
            return min(1, breath + goalGradient)
        case .finished:
            return 1
        case .paused:
            return min(1, 0.55 + goalGradient * 0.6)
        default:
            return 0.32
        }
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
        intervalAnchor = nil
        pausedIntervalFraction = 0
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
        intervalAnchor = Date()
        pausedIntervalFraction = 0
        repTickSignal &+= 1
        engine.startTicking(
            intervalSeconds: settings.intervalSeconds,
            targetReps: settings.targetReps,
            currentRep: { [weak self] in self?.currentRep ?? 0 }
        )
        syncIdleTimer()
    }

    private func pauseSession() {
        if let anchor = intervalAnchor {
            let elapsed = Date().timeIntervalSince(anchor)
            pausedIntervalFraction = min(1, max(0, elapsed / max(intervalSeconds, 0.1)))
        }
        intervalAnchor = nil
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
        intervalAnchor = Date()
        pausedIntervalFraction = 0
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
        intervalAnchor = nil
        pausedIntervalFraction = 0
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
        intervalAnchor = Date()
        repTickSignal &+= 1
        audio.play(settings.tickSound)
        if settings.hapticsEnabled {
            HapticFeedback.light()
        }
    }

    private func completeSession() {
        engine.stopTicking()
        phase = .finished
        currentRep = targetReps
        intervalAnchor = nil
        pausedIntervalFraction = 0
        repTickSignal &+= 1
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
        audio.play()
        syncIdleTimer()
    }

    private func syncIdleTimer() {
        UIApplication.shared.isIdleTimerDisabled = (phase == .running)
    }
}
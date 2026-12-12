import Foundation
import SwiftData

/// Singleton-style app configuration (one row created at first launch).
@Model
final class PracticeSettings {
    var targetReps: Int
    var intervalSeconds: Double
    var tickSoundRaw: String
    var hapticsEnabled: Bool
    var autoFocusLock: Bool
    var lockOnLeave: Bool
    var practiceIntention: String
    var totalSessions: Int
    var totalReps: Int
    var lastSessionAt: Date?
    var onboardingComplete: Bool
    var displayName: String
    var isPremium: Bool
    var everPremium: Bool
    var reminderEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int
    var createdAt: Date

    init(
        targetReps: Int = 108,
        intervalSeconds: Double = 1.5,
        tickSoundRaw: String = TickSound.mala.rawValue,
        hapticsEnabled: Bool = true,
        autoFocusLock: Bool = true,
        lockOnLeave: Bool = true,
        practiceIntention: String = "",
        totalSessions: Int = 0,
        totalReps: Int = 0,
        lastSessionAt: Date? = nil,
        onboardingComplete: Bool = false,
        displayName: String = "",
        isPremium: Bool = false,
        everPremium: Bool = false,
        reminderEnabled: Bool = false,
        reminderHour: Int = 8,
        reminderMinute: Int = 0,
        createdAt: Date = .now
    ) {
        self.targetReps = targetReps
        self.intervalSeconds = intervalSeconds
        self.tickSoundRaw = tickSoundRaw
        self.hapticsEnabled = hapticsEnabled
        self.autoFocusLock = autoFocusLock
        self.lockOnLeave = lockOnLeave
        self.practiceIntention = PracticeIntention.normalize(practiceIntention)
        self.totalSessions = totalSessions
        self.totalReps = totalReps
        self.lastSessionAt = lastSessionAt
        self.onboardingComplete = onboardingComplete
        self.displayName = DisplayName.normalize(displayName)
        self.isPremium = isPremium
        self.everPremium = everPremium
        self.reminderEnabled = reminderEnabled
        self.reminderHour = min(23, max(0, reminderHour))
        self.reminderMinute = min(59, max(0, reminderMinute))
        self.createdAt = createdAt
    }

    var canStartNewSession: Bool {
        SubscriptionAccess.hasFreeAccess(isPremium: isPremium, totalSessions: totalSessions)
    }

    var tickSound: TickSound {
        get { TickSound.resolved(rawValue: tickSoundRaw) }
        set { tickSoundRaw = newValue.rawValue }
    }
}
import Foundation
import WidgetKit

enum WidgetDataStore {
    @MainActor
    static func sync(settings: PracticeSettings, sessionHistory: [SessionRecord]) {
        guard let defaults = UserDefaults(suiteName: WidgetAppGroup.suiteName) else { return }

        let currentStreak = PracticeStats.currentStreak(from: sessionHistory)
        let repsThisWeek = PracticeStats.repsInLastDays(from: sessionHistory, days: 7)

        defaults.set(currentStreak, forKey: "currentStreak")
        defaults.set(repsThisWeek, forKey: "repsThisWeek")
        defaults.set(settings.totalSessions, forKey: "totalSessions")
        defaults.set(settings.targetReps, forKey: "targetReps")
        defaults.set(settings.intervalSeconds, forKey: "delay")
        defaults.set(settings.tickSound.rawValue, forKey: "sound")

        WidgetCenter.shared.reloadAllTimelines()
    }
}
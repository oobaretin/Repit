import Foundation

/// Streak and rolling rep stats (parity with Capacitor `practiceStats.ts`).
enum PracticeStats {
    static let maxSessionHistory = 100

    static func localDateKey(from date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let y = parts.year ?? 0
        let m = parts.month ?? 0
        let d = parts.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    static func previousDayKey(_ key: String, calendar: Calendar = .current) -> String? {
        let components = key.split(separator: "-").compactMap { Int($0) }
        guard components.count == 3 else { return nil }
        var dateComponents = DateComponents()
        dateComponents.year = components[0]
        dateComponents.month = components[1]
        dateComponents.day = components[2]
        guard let date = calendar.date(from: dateComponents),
              let previous = calendar.date(byAdding: .day, value: -1, to: date)
        else { return nil }
        return localDateKey(from: previous, calendar: calendar)
    }

    private static func uniquePracticeDays(from records: [SessionRecord], calendar: Calendar = .current) -> [String] {
        let keys = records.map { localDateKey(from: $0.completedAt, calendar: calendar) }
        return Array(Set(keys)).sorted()
    }

    static func longestStreak(from records: [SessionRecord], calendar: Calendar = .current) -> Int {
        let days = uniquePracticeDays(from: records, calendar: calendar)
        guard !days.isEmpty else { return 0 }
        if days.count == 1 { return 1 }

        var longest = 1
        var run = 1
        for index in 1 ..< days.count {
            if previousDayKey(days[index], calendar: calendar) == days[index - 1] {
                run += 1
                longest = max(longest, run)
            } else {
                run = 1
            }
        }
        return longest
    }

    /// Consecutive practice days ending today, or yesterday if none today.
    static func currentStreak(from records: [SessionRecord], calendar: Calendar = .current) -> Int {
        guard !records.isEmpty else { return 0 }

        let daySet = Set(records.map { localDateKey(from: $0.completedAt, calendar: calendar) })
        let today = localDateKey(from: .now, calendar: calendar)
        var anchor = today

        if !daySet.contains(today) {
            guard let yesterday = previousDayKey(today, calendar: calendar), daySet.contains(yesterday) else {
                return 0
            }
            anchor = yesterday
        }

        var streak = 0
        var cursor: String? = anchor
        while let key = cursor, daySet.contains(key) {
            streak += 1
            cursor = previousDayKey(key, calendar: calendar)
        }
        return streak
    }

    static func repsInLastDays(from records: [SessionRecord], days: Int) -> Int {
        let cutoff = Date().addingTimeInterval(-Double(days) * 24 * 60 * 60)
        return records
            .filter { $0.completedAt >= cutoff }
            .reduce(0) { $0 + $1.reps }
    }
}
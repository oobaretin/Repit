import Foundation

enum ReminderTimeFormat {
    static func clamp(hour: Int, minute: Int) -> (hour: Int, minute: Int) {
        (
            min(23, max(0, hour)),
            min(59, max(0, minute))
        )
    }

    static func displayTime(hour: Int, minute: Int) -> String {
        let clamped = clamp(hour: hour, minute: minute)
        var components = DateComponents()
        components.hour = clamped.hour
        components.minute = clamped.minute
        let calendar = Calendar.current
        let date = calendar.date(from: components) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}
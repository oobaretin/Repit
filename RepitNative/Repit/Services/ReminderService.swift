import Foundation
import UserNotifications

struct ReminderSyncResult {
    let ok: Bool
    let message: String
}

enum ReminderService {
    private static let notificationId = "repit.daily-practice"

    @MainActor
    static func sync(settings: PracticeSettings) async -> ReminderSyncResult {
        let center = UNUserNotificationCenter.current()

        if !settings.reminderEnabled {
            await cancel(center: center)
            return ReminderSyncResult(ok: true, message: "Daily reminder off.")
        }

        let (hour, minute) = ReminderTimeFormat.clamp(
            hour: settings.reminderHour,
            minute: settings.reminderMinute
        )
        settings.reminderHour = hour
        settings.reminderMinute = minute

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if !granted {
                return ReminderSyncResult(
                    ok: false,
                    message: "Allow notifications in Settings to enable your daily reminder."
                )
            }
        } catch {
            return ReminderSyncResult(ok: false, message: "Could not enable notifications.")
        }

        await cancel(center: center)

        let content = UNMutableNotificationContent()
        content.title = "Time for practice"
        content.body = "Open Repit for your daily repetition session."
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: notificationId,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {
            return ReminderSyncResult(ok: false, message: "Could not schedule reminder. Try again.")
        }

        let at = ReminderTimeFormat.displayTime(hour: hour, minute: minute)
        return ReminderSyncResult(ok: true, message: "Daily reminder set for \(at).")
    }

    @MainActor
    private static func cancel(center: UNUserNotificationCenter) async {
        center.removePendingNotificationRequests(withIdentifiers: [notificationId])
    }
}
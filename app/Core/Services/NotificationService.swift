//
//  NotificationService.swift
//  LeanLife
//

import Foundation
import UserNotifications

/// Schedules and manages local wellness reminders and notification permissions.
@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func syncReminders(with preferences: NotificationPreferences) async {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        center.removeAllPendingNotificationRequests()

        if preferences.hydrationRemindersEnabled {
            scheduleDailyReminder(
                id: "leanlife.hydration",
                title: "Hydration Check-In",
                body: "Have a glass of water to stay energized and support your daily wellness goal.",
                hour: min(max(preferences.reminderHour + 2, 8), 20),
                minute: 0
            )
        }

        if preferences.mealRemindersEnabled {
            scheduleDailyReminder(
                id: "leanlife.meals",
                title: "Log Your Meals",
                body: "Take 30 seconds to log today's meals and review your macro balance.",
                hour: 19,
                minute: 0
            )
        }

        if preferences.workoutRemindersEnabled {
            scheduleDailyReminder(
                id: "leanlife.workout",
                title: "Daily Movement Reminder",
                body: "Even a 20-minute walk or mobility flow builds lasting momentum.",
                hour: max(7, min(preferences.reminderHour, 20)),
                minute: 30
            )
        }
    }

    private func scheduleDailyReminder(id: String, title: String, body: String, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request)
    }
}

//
//  ProfileViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import Combine
import UserNotifications

@MainActor
class ProfileViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var user: User?
    @Published var isLoading: Bool = false
    @Published var reminderEnabled: Bool = false
    @Published var reminderTime: Date = defaultReminderTime
    @Published var errorMessage: String?
    @Published var summary: StatsSummary?

    // MARK: - Private Properties
    private let authService = AuthService.shared
    private let moodService = MoodService.shared

    // MARK: - Static Properties
    private static var defaultReminderTime: Date {
        var components = DateComponents()
        components.hour = 21
        components.minute = 30
        return Calendar.current.date(from: components) ?? Date()
    }

    // MARK: - Methods

    func loadUser() async {
        isLoading = true

        do {
            user = try await authService.getCurrentUser()
        } catch {
            // 使用缓存的用户信息
        }

        // 加载统计摘要
        do {
            summary = try await moodService.getStatsSummary()
        } catch {
            // 静默失败
        }

        // 加载提醒设置
        loadReminderSettings()

        isLoading = false
    }

    func logout(completion: @escaping () -> Void) async {
        await authService.logout()
        completion()
    }

    func saveReminderSettings() {
        UserDefaults.standard.set(reminderEnabled, forKey: "reminderEnabled")
        UserDefaults.standard.set(reminderTime, forKey: "reminderTime")

        if reminderEnabled {
            scheduleReminder()
        } else {
            cancelReminder()
        }
    }

    // MARK: - Private Methods

    private func loadReminderSettings() {
        reminderEnabled = UserDefaults.standard.bool(forKey: "reminderEnabled")
        if let time = UserDefaults.standard.object(forKey: "reminderTime") as? Date {
            reminderTime = time
        }
    }

    private func scheduleReminder() {
        // 请求通知权限
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = "心情记录"
            content.body = "今天过得怎么样？来记录一下吧 💭"
            content.sound = .default

            let calendar = Calendar.current
            let components = calendar.dateComponents([.hour, .minute], from: self.reminderTime)

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: "dailyReminder", content: content, trigger: trigger)

            UNUserNotificationCenter.current().add(request)
        }
    }

    private func cancelReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyReminder"])
    }
}

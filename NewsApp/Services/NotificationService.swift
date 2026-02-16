//
//  NotificationService.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UserNotifications

final class NotificationService {
    
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()
    
    private init() {}
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    // MARK: - Scheduled Alerts
    
    func scheduleDailyTrendingAlert() {
        // avoid stacking duplicates
        center.removePendingNotificationRequests(withIdentifiers: ["daily_trending"])
        
        let content = UNMutableNotificationContent()
        content.title = "📰 Today's Headlines"
        content.body = "Check out what's trending in the news right now."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = AppConstants.Notification.dailyHour
        dateComponents.minute = AppConstants.Notification.dailyMinute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "daily_trending",
            content: content,
            trigger: trigger
        )
        
        center.add(request)
    }
    
    /// One-off notification, useful for breaking news or testing
    func scheduleBreakingNewsAlert(title: String, body: String, after seconds: TimeInterval = 60) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(
            identifier: "breaking_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        center.add(request)
    }
}

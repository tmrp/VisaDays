import UserNotifications
import Foundation

enum NotificationService {
    static func requestPermission() async {
        try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    static func schedule(for visa: Visa, daysInAdvance: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [visa.id.uuidString])

        guard !visa.isExpired,
              let triggerDate = Calendar.current.date(byAdding: .day, value: -daysInAdvance, to: visa.endDate),
              triggerDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Visa Expiring Soon"
        content.body = "Your \(visa.countryName) visa expires in \(daysInAdvance) day\(daysInAdvance == 1 ? "" : "s")."
        content.sound = .default
        content.userInfo = ["visaID": visa.id.uuidString]

        var components = Calendar.current.dateComponents([.year, .month, .day], from: triggerDate)
        components.hour = 9
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: visa.id.uuidString, content: content, trigger: trigger)
        center.add(request)
    }

    static func cancel(visaID: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [visaID.uuidString])
    }
}

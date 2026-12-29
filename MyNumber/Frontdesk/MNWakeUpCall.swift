import Foundation
import UserNotifications

struct MNWakeUpCall {
    static let mnEvening = "mn.call.evening"
    static let mnMorning = "mn.call.morning"

    static func mnBook(departure: Date, eveningMinute: Int, leadMinutes: Int) {
        mnCancel()
        let mnEveningMoment = MNClock.mnMoment(day: MNClock.mnDay(departure, plus: -1), minute: eveningMinute)
        mnRing(mnEvening, moment: mnEveningMoment, body: String(format: MNWords.mnLine("call.evening.body"), departure.formatted(date: .omitted, time: .shortened)))
        let mnMorningMoment = departure.addingTimeInterval(Double(-leadMinutes * 60))
        mnRing(mnMorning, moment: mnMorningMoment, body: String(format: MNWords.mnLine("call.morning.body"), departure.formatted(date: .omitted, time: .shortened)))
    }

    static func mnCancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [mnEvening, mnMorning])
    }

    private static func mnRing(_ mnName: String, moment: Date, body: String) {
        if (moment <= Date()) {
            return
        }
        let mnContent = UNMutableNotificationContent()
        mnContent.title = MNWords.mnLine(mnName == mnEvening ? "call.evening.title" : "call.morning.title")
        mnContent.body = body
        mnContent.sound = .default
        let mnParts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: moment)
        let mnTrigger = UNCalendarNotificationTrigger(dateMatching: mnParts, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: mnName, content: mnContent, trigger: mnTrigger))
    }
}

class MNBellboy: NSObject, UNUserNotificationCenterDelegate {
    var mnOnTap: () -> Void = {
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        mnOnTap()
        completionHandler()
    }
}

import Foundation
import UserNotifications

final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            return granted
        } catch {
            return false
        }
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }

    // MARK: - Schedule Notifications

    func schedulePeriodReminder(date: Date, daysBeforeAlert: Int = 2) {
        let alertDate = date.adding(days: -daysBeforeAlert)
        guard alertDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "💗 Sua menstruação está chegando"
        content.body = "Sua menstruação deve chegar em \(daysBeforeAlert) dias. Prepare-se!"
        content.sound = .default
        content.categoryIdentifier = "PERIOD_REMINDER"

        scheduleNotification(
            id: "period_reminder_\(daysBeforeAlert)_days",
            content: content,
            date: alertDate
        )
    }

    func scheduleFertileWindowNotification(start: Date) {
        guard start > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "🥚 Sua janela fértil começa hoje!"
        content.body = "Os próximos 5 dias são seus mais férteis. Não esqueça de registrar sua temperatura e muco cervical."
        content.sound = .default

        scheduleNotification(id: "fertile_window_start", content: content, date: start)
    }

    func scheduleOvulationNotification(date: Date) {
        guard date > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "✨ Hoje é seu dia mais fértil!"
        content.body = "A ovulação está prevista para hoje. Se você está tentando engravidar, este é o momento!"
        content.sound = .default

        scheduleNotification(id: "ovulation_day", content: content, date: date)
    }

    func scheduleDailyLogReminder(hour: Int = 20, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "📋 Hora do seu registro diário"
        content.body = "Como você está hoje? Registre seus sintomas e humor na Iara."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_log_reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleBBTReminder(hour: Int = 6, minute: Int = 30) {
        let content = UNMutableNotificationContent()
        content.title = "🌡️ Hora de medir a temperatura basal"
        content.body = "Meça antes de se levantar para um resultado preciso."
        content.sound = UNNotificationSound(named: UNNotificationSoundName("gentle_chime.caf"))

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "bbt_reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func schedulePregnancyWeekUpdate(week: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🤰 Você está na semana \(week)!"
        content.body = "Seu bebê está crescendo. Abra a Iara para ver o desenvolvimento desta semana."
        content.sound = .default

        scheduleNotification(
            id: "pregnancy_week_\(week)",
            content: content,
            date: Date().adding(days: 7)
        )
    }

    // MARK: - Cancel Notifications

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelPeriodReminders() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["period_reminder_1_days", "period_reminder_2_days", "period_reminder_3_days"]
        )
    }

    // MARK: - Helpers

    private func scheduleNotification(id: String, content: UNMutableNotificationContent, date: Date) {
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}

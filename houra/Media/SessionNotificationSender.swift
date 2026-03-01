import Foundation
import UserNotifications

@MainActor
protocol SessionNotificationSending: AnyObject {
    func requestAuthorizationIfNeeded()
    func notifySessionCompleted(goal: String)
}

@MainActor
final class SessionNotificationSender: SessionNotificationSending {
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func requestAuthorizationIfNeeded() {
        Task {
            _ = await ensureAuthorized()
        }
    }

    func notifySessionCompleted(goal: String) {
        Task {
            guard await ensureAuthorized() else { return }

            let content = UNMutableNotificationContent()
            content.title = "Houra"
            if goal.isEmpty {
                content.body = "Session completed."
            } else {
                content.body = "Session completed: \(goal)"
            }
            content.sound = .default

            let request = UNNotificationRequest(
                identifier: "houra.session.completed.\(UUID().uuidString)",
                content: content,
                trigger: nil
            )

            try? await center.add(request)
        }
    }

    private func ensureAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        case .denied:
            return false
        @unknown default:
            return false
        }
    }
}

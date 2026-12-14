import AppIntents
import UserNotifications
import UIKit

enum Keys {
    static let enabled = "enabled", headline = "headline", message = "message"
    static let delay = "startSeconds", interval = "repeatSeconds", grass = "grassMode"
    static func duration(_ seconds: Int) -> Int { min(600, max(3, seconds)) }
    static let title = "GET OFF REELS!"
    static let body = "Take a breath. Is this how you want to spend your time?"
}

enum AlertError: LocalizedError {
    case denied
    var errorDescription: String? { "Allow notifications for Get Off in Settings." }
}

actor Session {
    static let shared = Session()
    private let center = UNUserNotificationCenter.current()
    private var generation = UUID()
    private var current: String? {
        get { UserDefaults.standard.string(forKey: "session") }
        set { UserDefaults.standard.set(newValue, forKey: "session") }
    }

    private func ids(_ key: String) -> [String] {
        (0..<60).map { "\(key).\($0)" }
    }

    func stop(matching key: String? = nil) {
        if let key, key != current { return }
        generation = UUID()
        if let current {
            let requests = ids(current)
            center.removePendingNotificationRequests(withIdentifiers: requests)
            center.removeDeliveredNotifications(withIdentifiers: requests)
        }
        current = nil
        UserDefaults.standard.removeObject(forKey: "firstDue")
        UserDefaults.standard.removeObject(forKey: "lastDue")
    }

    private var needsPhoto: Bool {
        let now = Date().timeIntervalSince1970
        let prefs = UserDefaults.standard
        return prefs.bool(forKey: Keys.grass) && current != nil && now >= prefs.double(forKey: "firstDue")
            && now <= prefs.double(forKey: "lastDue")
    }

    func tapped(_ key: String) {
        if !UserDefaults.standard.bool(forKey: Keys.grass) { stop(matching: key) }
    }

    func leave() {
        if !needsPhoto { stop() }
    }

    private func content(session: String? = nil) -> UNMutableNotificationContent {
        let prefs = UserDefaults.standard
        let result = UNMutableNotificationContent()
        func field(_ key: String, _ fallback: String) -> String {
            let value = prefs.string(forKey: key)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return value.isEmpty ? fallback : value
        }
        result.title = field(Keys.headline, Keys.title)
        result.body = field(Keys.message, Keys.body)
        result.sound = .default
        if let session {
            result.threadIdentifier = "reminders"
            result.userInfo = ["session": session]
        }
        return result
    }

    func test() async throws {
        try await center.add(UNNotificationRequest(identifier: "test", content: content(),
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)))
    }

    func start() async throws {
        if needsPhoto { return }
        stop()
        let token = generation
        let prefs = UserDefaults.standard
        guard prefs.bool(forKey: Keys.enabled) else { return }
        let settings = await center.notificationSettings()
        guard generation == token else { return }
        guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else {
            throw AlertError.denied
        }
        let key = token.uuidString
        current = key
        let delay = Keys.duration(prefs.object(forKey: Keys.delay) as? Int ?? 5)
        let interval = Keys.duration(prefs.object(forKey: Keys.interval) as? Int ?? 5)
        let notice = content(session: key)
        let origin = Date()
        let first = origin.timeIntervalSince1970 + Double(delay)
        prefs.set(first, forKey: "firstDue")
        prefs.set(first + Double(59 * interval), forKey: "lastDue")
        do {
            for (index, id) in ids(key).enumerated() {
                try Task.checkCancellation()
                let due = origin.addingTimeInterval(Double(delay + index * interval))
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, due.timeIntervalSinceNow), repeats: false)
                try await center.add(UNNotificationRequest(identifier: id, content: notice, trigger: trigger))
                // An end action can run while iOS accepts this individual request.
                guard generation == token else {
                    center.removePendingNotificationRequests(withIdentifiers: [id])
                    return
                }
            }
        } catch {
            stop(matching: key)
            throw error
        }
    }
}

struct StartSession: AppIntent {
    static var title: LocalizedStringResource = "Start Get Off Reminders"
    static var openAppWhenRun: Bool = false
    func perform() async throws -> some IntentResult {
        try await Session.shared.start()
        return .result()
    }
}

struct EndSession: AppIntent {
    static var title: LocalizedStringResource = "Stop Get Off Reminders"
    static var openAppWhenRun: Bool = false
    func perform() async throws -> some IntentResult {
        await Session.shared.leave()
        return .result()
    }
}

final class Delegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        if let key = response.notification.request.content.userInfo["session"] as? String {
            await Session.shared.tapped(key)
        }
    }
}

struct GetOffShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartSession(), phrases: ["Start \(.applicationName) reminders"],
                    shortTitle: "Start reminders", systemImageName: "bell.fill")
        AppShortcut(intent: EndSession(), phrases: ["Stop \(.applicationName) reminders"],
                    shortTitle: "Stop reminders", systemImageName: "bell.slash.fill")
    }
}

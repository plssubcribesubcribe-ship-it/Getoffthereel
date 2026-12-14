import SwiftUI
import UserNotifications

@main
struct GetOffApp: App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            Dashboard().preferredColorScheme(.dark).tint(.signal)
        }
    }
}

extension Color {
    static let signal = Color(red: 1, green: 0.225, blue: 0.26)
}

struct Dashboard: View {
    @AppStorage(Keys.enabled) var enabled = false
    @AppStorage(Keys.headline) var headline = Keys.title
    @AppStorage(Keys.message) var message = Keys.body
    @AppStorage(Keys.delay) var delay = 5
    @AppStorage(Keys.interval) var interval = 1
    @State private var guide = false
    @State private var blocked = false
    @State private var problem = ""
    @Environment(\.scenePhase) var phase
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    func authorize(test: Bool) async {
        do {
            let allowed = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            blocked = !allowed
            guard allowed else { enabled = false; return }
            if test { try await Session.shared.test() }
        } catch {
            problem = error.localizedDescription
            if !test { enabled = false }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "hand.raised.fill").foregroundStyle(Color.signal)
                    Text("Get Off").tracking(-1.5)
                }.font(.system(.largeTitle, design: .rounded, weight: .black))
                VStack(alignment: .leading, spacing: 18) {
                    Toggle(isOn: $enabled) {
                        Label(enabled ? "Reminders on" : "Reminders off",
                              systemImage: enabled ? "bell.fill" : "bell.slash.fill")
                        .font(.headline)
                    }
                    Divider()
                    Button { guide = true } label: {
                        HStack {
                            Label("Choose apps in Shortcuts", systemImage: "square.grid.2x2.fill")
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.bold())
                        }.font(.subheadline.bold())
                    }
                }.card().background(Color.signal.opacity(enabled ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 24))
                if blocked {
                    Link("Allow notifications in Settings", destination: URL(string: UIApplication.openSettingsURLString)!)
                }
                caption("Timing")
                VStack(spacing: 16) {
                    timing("Start after", $delay)
                    Divider()
                    timing("Repeat every", $interval)
                }.card()
                caption("Your reminder")
                VStack(alignment: .leading, spacing: 12) {
                    Text("Title").font(.caption).foregroundStyle(.secondary)
                    TextField(Keys.title, text: $headline, axis: .vertical).font(.headline)
                    Divider()
                    Text("Message").font(.caption).foregroundStyle(.secondary)
                    TextField(Keys.body, text: $message, axis: .vertical).lineLimit(2...6)
                }.card()
                Button { Task { await authorize(test: true) } } label: {
                    Label("Send test notification", systemImage: "paperplane.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 17)
                        .background(Color.signal, in: RoundedRectangle(cornerRadius: 18))
                        .foregroundStyle(.black)
                }
                Text("Set up both automations first. Each opening schedules up to 60 reminders. Changes apply on the next opening.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.padding(20)
        }
        .background(Color.black.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .animation(reduceMotion ? nil : .snappy, value: enabled)
        .onChange(of: enabled) { _, value in
            Task {
                if value { await authorize(test: false) }
                else { await Session.shared.stop() }
            }
        }
        .task(id: phase) {
            guard phase == .active else { return }
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            blocked = settings.authorizationStatus == .denied
            if blocked { enabled = false }
        }
        .alert("Notification error", isPresented: Binding(get: { !problem.isEmpty }, set: { _ in problem = "" })) {
            Button("OK") {}
        } message: { Text(problem) }
        .sheet(isPresented: $guide) { Guide() }
    }

    func caption(_ name: String) -> some View {
        Text(name.uppercased()).font(.caption.bold()).tracking(1.8).foregroundStyle(.secondary).padding(.leading, 5)
    }

    func timing(_ label: String, _ minutes: Binding<Int>) -> some View {
        Stepper(value: minutes, in: 1...120) {
            VStack(alignment: .leading, spacing: 3) {
                Text(label).font(.subheadline).foregroundStyle(.secondary)
                Text("\(minutes.wrappedValue) min").font(.system(.title2, design: .rounded, weight: .bold))
                    .monospacedDigit().contentTransition(.numericText())
                    .animation(reduceMotion ? nil : .snappy, value: minutes.wrappedValue)
            }
        }
    }
}

extension View {
    func card() -> some View {
        padding(19).background(Color(white: 0.09), in: RoundedRectangle(cornerRadius: 24))
    }
}

struct Guide: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("1   •   Open") {
                    Text("In Shortcuts → Automation, tap + and select App. Tap Choose and pick the apps you want to monitor. Leave Get Off out.")
                    Text("Select only Is Opened and Run Immediately. Tap Next, create a blank automation and search for Start Get Off Reminders. Add it and save.")
                }
                Section("2   •   Close") {
                    Text("Create a second App automation with exactly the same apps. Select only Is Closed and Run Immediately. Add Stop Get Off Reminders and save.")
                }
                Section("3   •   Check") {
                    Text("Turn reminders on, allow alerts and open a selected app. Tap an alert to open Get Off and stop the session. Swiping it away keeps the timer running.")
                    Text("Only Shortcuts knows your selection. Edit both automations when it changes. Delayed or missed actions can cause late or stray alerts. Switch reminders off to clear them.")
                }
            }
            .navigationTitle("Choose apps")
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}

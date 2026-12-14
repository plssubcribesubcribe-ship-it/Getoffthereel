import SwiftUI
import PhotosUI
import Vision
import ImageIO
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
    @AppStorage(Keys.interval) var interval = 5
    @AppStorage(Keys.grass) var grass = false
    @AppStorage("firstDue") var first = 0.0
    @AppStorage("lastDue") var last = 0.0
    @AppStorage("session") var session = ""
    @State private var starting = false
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
                            Label("SideStore & LiveContainer setup", systemImage: "square.grid.2x2.fill")
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.bold())
                        }.font(.subheadline.bold())
                    }
                }.card().background(Color.signal.opacity(enabled ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 24))
                if blocked {
                    Link("Allow notifications in Settings", destination: URL(string: UIApplication.openSettingsURLString)!)
                }
                VStack(alignment: .leading, spacing: 14) {
                    Picker("Mode", selection: $grass) {
                        Text("Just reminders").tag(false)
                        Text("Grass photo").tag(true)
                    }.pickerStyle(.segmented)
                    if grass {
                        GrassCheck(key: session).id(session)
                    } else {
                        Text("Tap a notification to stop. With the close automation, leaving the selected app also stops reminders.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }.card()
                .onChange(of: grass) { _, _ in
                    let previous = session
                    if !previous.isEmpty { Task { await Session.shared.stop(matching: previous) } }
                }
                if enabled {
                    TimelineView(.periodic(from: .now, by: 1)) { tick in
                        VStack(alignment: .leading, spacing: 12) {
                            if !session.isEmpty && tick.date.timeIntervalSince1970 <= last {
                                if tick.date.timeIntervalSince1970 < first {
                                    Text("First reminder").font(.caption)
                                    Text(Date(timeIntervalSince1970: first), style: .timer)
                                        .font(.title.bold()).monospacedDigit()
                                }
                                if tick.date.timeIntervalSince1970 >= first {
                                    Label("Reminders active", systemImage: "bell.badge.fill")
                                }
                                if !grass || tick.date.timeIntervalSince1970 < first {
                                    Button("Stop session") { Task { await Session.shared.stop() } }
                                }
                            } else {
                                Button {
                                    starting = true
                                    Task {
                                        defer { starting = false }
                                        do { try await Session.shared.start() }
                                        catch { problem = error.localizedDescription }
                                    }
                                } label: {
                                    Label("Start manually", systemImage: "play.fill")
                                        .frame(maxWidth: .infinity)
                                }.buttonStyle(.borderedProminent).disabled(starting)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading).card()
                    }
                }
                caption("Timing")
                VStack(spacing: 16) {
                    timing("Start after", $delay)
                    Divider()
                    timing("Repeat every", $interval)
                    Text("3 seconds to 10 minutes each. Switching modes ends the current session.")
                        .font(.footnote).foregroundStyle(.secondary)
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
                Text("Up to 60 alerts per session. iOS may delay or group them. Changes apply next time. Switch reminders off to cancel at any time, including if going outside is unsafe.")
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

    func timing(_ label: String, _ value: Binding<Int>) -> some View {
        let total = Keys.duration(value.wrappedValue)
        let minutes = Binding<Int>(get: { total / 60 }, set: { m in
            value.wrappedValue = Keys.duration(60 * m + total % 60)
        })
        let seconds = Binding<Int>(get: { total % 60 }, set: { s in
            value.wrappedValue = Keys.duration(60 * (total / 60) + s)
        })
        let lower = total < 60 ? 3 : 0
        let upper = total == 600 ? 0 : 59
        return VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.subheadline.bold())
            HStack {
                Picker("Minutes", selection: minutes) {
                    ForEach(0...10, id: \.self) { m in Text("\(m) min").tag(m) }
                }.accessibilityLabel("\(label) minutes")
                Divider().frame(height: 24)
                Picker("Seconds", selection: seconds) {
                    ForEach(lower...upper, id: \.self) { s in Text("\(s) sec").tag(s) }
                }.accessibilityLabel("\(label) seconds")
            }.pickerStyle(.menu).frame(maxWidth: .infinity)
                .padding(6).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

extension View {
    func card() -> some View {
        padding(19).background(Color(white: 0.09), in: RoundedRectangle(cornerRadius: 24))
    }
}


struct GrassCheck: View {
    let key: String
    @State private var item: PhotosPickerItem?
    @State private var busy = false
    @State private var feedback = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Touch grass", systemImage: "leaf.fill").font(.title2.bold())
            Text(key.isEmpty ? "Try a photo now, or start a session below after enabling reminders." : "Show your hand on grass to finish. Tapping an alert alone won’t stop it.")
                .font(.subheadline)
            PhotosPicker(selection: $item, matching: .images, preferredItemEncoding: .current) {
                Label(busy ? "Checking…" : "Choose grass photo", systemImage: "photo")
                    .frame(maxWidth: .infinity)
            }.buttonStyle(.borderedProminent).disabled(busy)
            if !feedback.isEmpty { Text(feedback).font(.subheadline.bold()) }
            Text("Checked on this phone. Get Off doesn’t save or send the picture. Detection can be wrong and cannot verify contact, identity or when it was taken.")
                .foregroundStyle(.secondary).font(.footnote)
        }
        .onChange(of: item) { _, selection in
            guard let selection else { return }
            busy = true
            feedback = ""
            Task {
                defer { item = nil; busy = false }
                do {
                    guard let data = try await selection.loadTransferable(type: Data.self) else {
                        feedback = "Choose a locally available photo."
                        return
                    }
                    let result = try await Task.detached(priority: .userInitiated) {
                        try inspectPhoto(data)
                    }.value
                    if let result { feedback = result }
                    else {
                        if key.isEmpty { feedback = "Photo accepted. This was a test." }
                        else { await Session.shared.stop(matching: key) }
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    }
                } catch { feedback = "Couldn’t read this photo. Try another saved on your phone." }
            }
        }
    }
}

private func inspectPhoto(_ data: Data) throws -> String? {
    let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: 1280
    ]
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    else { return "Try a different photo." }
    let hands = VNDetectHumanHandPoseRequest()
    hands.maximumHandCount = 1
    let scene = VNClassifyImageRequest()
    try VNImageRequestHandler(cgImage: image, options: [:]).perform([hands, scene])
    guard let hand = hands.results?.first,
          try hand.recognizedPoints(.all).values.filter({ $0.confidence > 0.3 }).count >= 4
    else { return "No clear hand detected. Include your fingers and wrist." }
    let grass = scene.results?.contains { label in
        label.confidence >= 0.08 && ["grass", "lawn", "meadow", "turf"].contains {
            label.identifier.lowercased().contains($0)
        }
    } ?? false
    return grass ? nil : "Grass wasn’t clear. Try a wider view with more lawn around your hand."
}

struct Guide: View {
    @Environment(\.dismiss) var dismiss
    @State private var live = false
    var body: some View {
        NavigationStack {
            List {
                Picker("Install method", selection: $live) {
                    Text("SideStore").tag(false)
                    Text("LiveContainer").tag(true)
                }.pickerStyle(.segmented)
                if live {
                    Section("1   •   Import") {
                        Text("Use + in LiveContainer to import GetOff.ipa. Open Get Off’s app settings. If available, enable Fix Local Notifications and Fix File Picker.")
                    }
                    Section("2   •   Test first") {
                        Text("Run Get Off, enable reminders and send a test. Try a five-second manual session and switch apps. Check both alert delivery and the photo picker. If tapping opens only LiveContainer, reopen Get Off inside it.")
                    }
                    Section("3   •   Start a session") {
                        Text("Tap Start manually before switching to your chosen app. This timer cannot tell when you leave. If both Get Off actions appear in Shortcuts, try the SideStore steps. Otherwise install directly with SideStore for automation.")
                    }
                } else {
                    Section("1   •   Install and test") {
                        Text("In SideStore → My Apps → +, choose GetOff.ipa. Launch Get Off once, enable reminders and send a test. If updating, keep your existing start and stop automations.")
                    }
                    Section("2   •   Select apps once to start") {
                        Text("Shortcuts → Automation → + → App → Choose. Select all target apps together, excluding Get Off. Choose only Is Opened → Run Immediately → Next → New Blank Automation. Search for the action below, add it and save.")
                        copyAction("Start Get Off Reminders")
                    }
                    Section("3   •   Cancel early exits") {
                        Text("Repeat with the same apps and only Is Closed. Use Run Immediately and add the action below. Leaving before the first reminder cancels the timer. After that, Grass photo stays active and Just reminders stops on exit.")
                        copyAction("Stop Get Off Reminders")
                    }
                }
                Section("Share a shortcut") {
                    Text("With Get Off installed directly, open Shortcuts → + → Add Action. Search for Start Get Off Reminders, add it and save as Start Get Off. Open its Share menu → Copy iCloud Link. Send that link. Repeat for Stop Get Off Reminders.")
                    Text("Friends need Get Off installed. They tap Add Shortcut, then pick their own apps in Automation. They can use Run Shortcut with the saved shortcut for each trigger.")
                    Link("Open Shortcuts", destination: URL(string: "shortcuts://")!)
                }
                Section("Finish") {
                    Text("Just reminders stops when you tap an alert. In Grass photo, take a picture in Camera, then tap Choose grass photo. You can always turn reminders off. Up to 60 alerts per session.")
                }
            }.navigationTitle("Setup")
            .toolbar { Button("Done") { dismiss() } }
        }
    }
    func copyAction(_ name: String) -> some View {
        Button { UIPasteboard.general.string = name } label: {
            Label(name, systemImage: "doc.on.doc")
        }.accessibilityHint("Copies this action name")
    }
}

# Get Off

Native SwiftUI app for iPhone running iOS 17 or later. No external packages, app account, analytics, network requests or server. The app stores its preferences in local UserDefaults. App selections live in your personal Shortcuts automations. Notification text may appear on the lock screen.

## Build on Windows

1. Extract the source ZIP. Install [Git for Windows](https://git-scm.com/download/win). On GitHub, create an empty repository named GetOff under your account. Leave README, license and .gitignore unchecked. Private is fine. Check your included macOS Actions minutes before running, especially on private repositories.
2. Open the extracted GetOff folder containing GetOff.xcodeproj in File Explorer. Type powershell in the address bar and press Enter. Run these commands after replacing YOUR-USERNAME. If Git requests an author identity, set git config user.name and git config user.email in this folder, then repeat the commit. Sign in to GitHub in the browser when prompted.

```powershell
git init -b main
git add .
git status --short
git commit -m "Build Get Off"
git remote add origin https://github.com/YOUR-USERNAME/GetOff.git
git push -u origin main
```

3. Check that .github/workflows/ipa.yml was committed. In the repository open Actions → Get Off IPA. The main push starts a build. For another build choose Run workflow on main. Enable Actions if disabled. The hosted Mac compiles a Release device build, checks the binary, plist and App Intents metadata, then packages Payload/GetOff.app. No Apple credentials or signing secrets belong in GitHub.
4. Open the successful run and download GetOff-unsigned under Artifacts. Extract that ZIP once to get GetOff.ipa. Keep the IPA intact. If the run fails, inspect the first error in Build for iPhone. This source package includes no prebuilt binary.

## Install

Use your existing SideStore setup or follow the [SideStore guide](https://docs.sidestore.io/). Transfer GetOff.ipa to Files on the iPhone, for example using iCloud Drive for Windows. With SideStore's required VPN active, open My Apps, tap + and select the IPA. SideStore signs the app with your Apple account. Keep a free app slot available. Follow SideStore's instructions for Developer Mode and trust if prompted. Refresh before seven days expire. Free accounts normally allow three active apps including SideStore. See the [SideStore FAQ](https://docs.sidestore.io/docs/faq.html). Building, signing and refreshing need connectivity. Reminders work offline while the installation is valid.

## Set up both automations

1. Launch Get Off once. Turn on reminders, allow notifications and tap Send test notification. The test is independent of the switch and arrives after about two seconds. Enable banners in Settings if needed.
2. Open Shortcuts → Automation → + (or New Automation) → App → Choose. Select Instagram or your preferred apps. Exclude Get Off. Select only **Is Opened**, choose **Run Immediately**, then Next → New Blank Automation. Search actions for **Start Get Off Reminders**, add it and save with Done. Use the Get Off action directly. Do not add Open App or Wait.
3. Create another App automation with the identical selection. Select only **Is Closed**, choose Run Immediately and add **Stop Get Off Reminders**. Save it. Update both lists together. If actions are missing, launch Get Off, reopen Shortcuts and look under Apps → Get Off. After reinstalling, reselect actions if necessary.
4. Set the title to GET OFF REELS!, start to 5 min and repeat to 1 min. Open Instagram. Expected alerts are around minutes 5, 6, 7 and so on. Changes to timing or text apply at the next start. Empty fields use defaults.

## Device checks

- Set both controls to one minute. Stay in a selected app for a little over two minutes. Expect two alerts. Swipe away the first banner to keep going.
- Leave for an unselected app. Wait over a minute and verify no further reminders. Reopen the selected app and check the first delay starts over.
- Tap a reminder. Get Off opens and ends that session. Verify silence for another interval. Disable reminders and repeat the opening test. No session should start. Relaunch to check saved settings.
- Test switching directly between two selected apps. If actions arrive out of order, leave both and reopen one. Check again in airplane mode after installation.

## Limits

iOS supplies [app switch triggers](https://support.apple.com/en-ae/guide/shortcuts/apde31e9638b/ios) through Shortcuts. Get Off cannot inspect the foreground app, distinguish Reels from other Instagram screens or verify continuous use. There is one shared session. A start replaces the previous schedule. A stop clears its pending and delivered reminders. A tap on a stale notification cannot cancel a newer session through the notification handler, though switching apps can trigger a close automation.

Each start schedules 60 individual [local notifications](https://developer.apple.com/library/archive/documentation/NetworkingInternet/Conceptual/RemoteNotificationsPG/SchedulingandHandlingLocalNotifications.html). A repeating interval trigger would tie the first delay to the repeat interval. Separate requests support independent values from 1 to 120 minutes without running a background timer. With 5 and 1 the last request is due at minute 64. Reopen to start another batch. iOS may deliver fewer alerts. Focus, summaries, permission changes and device state can affect timing. Locking the phone may leave a session active. Delayed, missing or reordered automations can cause missed or stray alerts. Turn the switch off to cancel outstanding session reminders. A test already requested may still arrive.

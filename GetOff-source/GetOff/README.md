# Get Off • Two modes

iPhone, iOS 17+. Turn reminders on, allow notifications, and send a test. Choose the delay and repeat interval before starting. Both Start after and Repeat every default to 0 min 5 sec. Each accepts 3 seconds through 10 minutes. Select minutes and seconds separately. iOS may group, silence or delay alerts. Each session schedules up to 60 individual alerts. At five-second intervals the last is due 4 minutes 55 seconds after the first.

## SideStore

1. In My Apps tap + and select the IPA. Open Get Off and allow notifications. Keep existing Get Off automations if upgrading.
2. In Shortcuts choose Automation → + → App → Choose. Select all target apps together, excluding Get Off. Choose only Is Opened and Run Immediately. Tap Next → New Blank Automation, search for Start Get Off Reminders, add it and save.
3. Repeat for the same apps with only Is Closed and Run Immediately. Add Stop Get Off Reminders. Tap either action name in the in-app setup guide to copy it.
4. Try a one-minute delay. Leave before it expires to test cancellation. Reopen and stay for the first reminder. Tap the alert. Just reminders stops on tap or exit. In Grass photo mode the photo challenge remains active after the first alert. A delayed automation can change the timing.

## LiveContainer

1. Import the IPA with +. In its per-app settings try Fix Local Notifications and Fix File Picker if available.
2. Open Get Off inside LiveContainer. Allow alerts, test delivery and tap Start manually before switching apps. A manual timer does not detect app changes. If a notification opens only LiveContainer, return to the guest manually.
3. Test the photo picker and notifications on your device. Guest actions may be unavailable in Shortcuts. If both appear, try the automation steps above. Use direct SideStore installation if these features fail.

## Share a shortcut

On an iPhone with Get Off installed directly, open Shortcuts → + → Add Action. Find Start Get Off Reminders and save it as Start Get Off. Open its Share menu → Copy iCloud Link and send that link. Repeat with Stop Get Off Reminders. Only share these simple actions. No scripts or passwords are needed.

Recipients install Get Off separately and review each link before tapping Add Shortcut. Each person selects their own apps under Automation. Use Run Shortcut with Start Get Off for Is Opened and Stop Get Off for Is Closed. The built-in actions also work directly without shared links.

## Finish safely

Select Grass photo on the main screen to reveal Choose grass photo. You can try it even with reminders off. A test photo does not count toward a future session. Switching modes ends the current session. In Just reminders mode no photo is required.

Use Camera to take a picture of your hand on grass, then return and tap Choose grass photo. No face needed. Get Off checks for a hand and grass locally using Vision. It cannot prove contact, identity or freshness. False matches and rejections are possible. The app does not upload or keep the photo. Your original remains in Photos and follows your iCloud settings. Choose a downloaded image for offline use. The master switch cancels at any time.

## Build

Keep the repository layout intact. Push to main or run Get Off IPA in GitHub Actions. Download GetOff-unsigned from a successful run and extract GetOff.ipa. No signing secrets required.


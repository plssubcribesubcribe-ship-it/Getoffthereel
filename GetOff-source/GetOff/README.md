# Get Off • Touch grass

iPhone, iOS 17+. Turn reminders on, allow notifications, and send a test. Choose the delay and repeat interval before starting. The default is five minutes followed by alerts every ten seconds. iOS may group, silence or delay alerts. Each session schedules up to 60 individual alerts. At ten-second intervals the last is due 9 minutes 50 seconds after the first.

## SideStore

1. In My Apps tap + and select the IPA. Open Get Off and allow notifications. Keep existing Get Off automations if upgrading.
2. In Shortcuts choose Automation → + → App → Choose. Select all target apps together, excluding Get Off. Choose only Is Opened and Run Immediately. Tap Next → New Blank Automation, search for Start Get Off Reminders, add it and save.
3. Repeat for the same apps with only Is Closed and Run Immediately. Add Stop Get Off Reminders. Tap either action name in the in-app setup guide to copy it.
4. Try a one-minute delay. Leave before it expires to test cancellation. Reopen and stay for the first reminder. Tap the alert. The photo challenge now remains active even after switching apps. A delayed automation can change the timing.

## LiveContainer

1. Import the IPA with +. In its per-app settings try Fix Local Notifications and Fix File Picker if available.
2. Open Get Off inside LiveContainer. Allow alerts, test delivery and tap Start manually before switching apps. A manual timer does not detect app changes. If a notification opens only LiveContainer, return to the guest manually.
3. Test the photo picker and notifications on your device. Guest actions may be unavailable in Shortcuts. If both appear, try the automation steps above. Use direct SideStore installation if these features fail.

## Finish safely

Use Camera to take a picture of your hand on grass, then return and tap Choose grass photo. No face needed. Get Off checks for a hand and grass locally using Vision. It cannot prove contact, identity or freshness. False matches and rejections are possible. The app does not upload or keep the photo. Your original remains in Photos and follows your iCloud settings. Choose a downloaded image for offline use. The master switch cancels at any time.

## Build

Keep the repository layout intact. Push to main or run Get Off IPA in GitHub Actions. Download GetOff-unsigned from a successful run and extract GetOff.ipa. No signing secrets required.

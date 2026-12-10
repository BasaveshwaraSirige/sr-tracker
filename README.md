# SR Tracker

A native SwiftUI iPhone app for tracking daily activity, expenses, habits, phone wellbeing, and campus reminders.

## Sections

- **Home** — daily overview, saved habit progress, and shortcuts
- **Activity** — daily step count and movement overview through Core Motion
- **Money** — manually recorded expenses and category budgets
- **Habits** — daily check-ins saved on the device
- **Wellbeing** — device battery level, focus session, and a Screen Time status placeholder
- **Campus** — assignments, meetings, internals, projects, and local reminders

The supplied SR logo is used in the app and as the iOS app icon.

## Open in Xcode

1. Open `SRTracker.xcodeproj`.
2. Choose the `SRTracker` scheme and an iPhone simulator or your connected iPhone.
3. Select your Apple development team under **Signing & Capabilities** if Xcode asks.
4. Press **Run**.

The project targets iOS 17 and later. On a physical iPhone, allow Motion access when prompted to read steps. Allow notifications if you want campus reminder alerts.

## Current limitations

- Expenses and habits are stored locally on this device; there is no cloud sync.
- Expenses must be entered manually. iOS apps cannot read other apps' Messages inbox directly.
- Screen Time reports and per-app battery use are not connected.
- Step counting and battery readings may be unavailable in the iOS simulator; check on a physical iPhone.
- This is a personal-use learning project, not an App Store release build.

See [LEARNING-GUIDE.md](LEARNING-GUIDE.md) for an explanation of the SwiftUI code and project structure.

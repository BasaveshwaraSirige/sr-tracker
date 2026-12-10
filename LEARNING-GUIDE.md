# SR Tracker: beginner guide

This is a native iPhone SwiftUI learning project. Open it in Xcode to explore the screens and build on it.

## What is in the project

- `SRTracker.xcodeproj/project.pbxproj` tells Xcode how to assemble the app, where its assets live, and which iOS versions it supports.
- `SRTracker/SRTrackerApp.swift` contains the SwiftUI screens and data models: Home, Activity, Money, Habits, Wellbeing, and Campus.
- `SRTracker/Info.plist` contains the app display name and the explanation shown when iOS asks for Motion access.
- `SRTracker/Assets.xcassets/SRLogo.imageset/` contains the supplied logo for use inside the app.
- `SRTracker/Assets.xcassets/AppIcon.appiconset/` contains the 1024 × 1024 iOS Home Screen icon made from the same logo.

## How the pieces work

### Navigation

`MainTabsView` displays six custom bottom buttons so every section remains visible. Each button selects a SwiftUI screen. SwiftUI redraws views when their `@State`, `@AppStorage`, or `@Published` values change.

### Step count

The Home and Activity screens ask Core Motion's `CMPedometer` for today's step total. iOS uses the message in `Info.plist` to explain why Motion access is requested. This version reads the count when a screen opens; it does not run a continuous background tracker. A physical iPhone is needed to see real step data.

### Expenses

`Expense` describes a transaction. `ExpenseStore` saves the list as JSON in `UserDefaults`, which is local to this app on this device. Money supports manual entry and deletion; it does not connect to a bank or read Messages.

### Habits

The five starter habit check-ins use `@AppStorage`, so their checked state persists locally on the device.

### Campus reminders

`CampusReminder` stores a title, type, notes, due time, priority, and completion state. `ReminderStore` saves reminders locally. Adding a reminder schedules a one-time iOS local notification after notification permission is granted.

## Open and run it

1. Open `SRTracker.xcodeproj` in Xcode.
2. Select the `SRTracker` scheme and an iPhone simulator or connected iPhone.
3. If asked, select your Apple development team in **Signing & Capabilities**.
4. Press **Run**. On a physical phone, allow Motion access for steps and notification access for reminder alerts when prompted.

## Current limits

- Expenses and habits are stored on this device; there is no account or cloud sync.
- Expenses are entered manually. iOS apps cannot read other apps' Messages inbox directly.
- Screen Time reports and per-app battery usage are not connected.
- Simulator step and battery readings may be unavailable.
- Receipt OCR, bank connections, and AI are not connected.
- This is a personal-use learning project, not an App Store release build.

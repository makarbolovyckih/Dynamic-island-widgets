# Island Hub — setup (about 10 minutes in Xcode)

Requires a Mac with Xcode. Source files only; I could not compile this for you.

1. Xcode → New Project → iOS App "IslandHub" (SwiftUI). Deployment target iOS 18.0 or later. Delete the default ContentView/App files.
2. File → New → Target → Widget Extension, name "IslandHubWidgets". Tick "Include Live Activity" and "Include Control Widget" (or untick all), then delete every generated Swift file in that target.
3. Drag the folders in:
   - App/IslandHubApp.swift  → app target only
   - Widgets/IslandHubWidgets.swift → widget target only
   - Shared/*.swift → BOTH targets (File Inspector → Target Membership)
4. Signing & Capabilities, on BOTH targets: set your Team, add "App Groups" with the same ID (e.g. group.com.yourname.IslandHub), and put that exact ID in Shared/Store.swift.
5. App target → Info tab, add:
   - Supports Live Activities = YES (NSSupportsLiveActivities)
   - NSCalendarsFullAccessUsageDescription
   - NSAppleMusicUsageDescription
   - NSLocationWhenInUseUsageDescription
   Widget extension Info: also set NSSupportsLiveActivities = YES.
6. Build Settings: set Swift Language Version to 5 if Swift 6 complains about static vars.
7. Plug in the iPhone 15, enable Developer Mode, Run. Open the app once and allow Calendar / Music / Location.
8. Control Center → + → Add a Control → pick "Island: …".

Free Apple ID: app expires after 7 days, re-run from Xcode to renew.

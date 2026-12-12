# Repit Native

**Primary iOS app** for Repit (SwiftUI). **iOS 17+**, SwiftData, on-device privacy.

The Capacitor/React app in the repo root is [deprecated](../docs/capacitor-legacy.md) for new work.

## Open in Xcode

```bash
open RepitNative/Repit.xcodeproj
```

Use **`RepitNative/Repit.xcodeproj`**, not `ios/App/App.xcworkspace` (legacy Capacitor). Scheme: **Repit** · destination: **BNW Dev**.

1. Scheme **Repit** → run destination **BNW Dev** (or any iOS 18 simulator; create one in **Window → Devices and Simulators** if needed)
2. **Signing & Capabilities** → your Personal Team (Debug bundle ID: `com.oobaretin.repit.native.dev`)
3. **Run** (⌘R)

CLI build for the booted **BNW Dev** sim:

```bash
cd RepitNative
xcodebuild -project Repit.xcodeproj -scheme Repit \
  -destination 'platform=iOS Simulator,name=BNW Dev' build
```

If the disk is nearly full, clear **Derived Data** (Xcode → Settings → Locations) or `rm -rf ~/Library/Developer/Xcode/DerivedData/Repit-*` before resolving Swift packages.

### “Missing package product ‘RevenueCat’”

Xcode’s package graph is out of date (CLI can still build). From repo root:

```bash
./scripts/diagnose-repit-native-spm.sh   # optional — writes .cursor/debug-a5c2d4.log
cd RepitNative && xcodebuild -resolvePackageDependencies -project Repit.xcodeproj -scheme Repit
```

In Xcode (with **RepitNative/Repit.xcodeproj** open): **File → Packages → Reset Package Caches**, then **Resolve Package Versions**, then **Product → Clean Build Folder** (⇧⌘K) and **Run**.

The scheme builds **Repit** and embeds **RepitWidgetExtension** (home-screen widget).

### App icon

Native uses the same mark as `brand/icon-primary.svg`. Regenerate for both stacks:

```bash
npm run generate:icons
cp ios/App/App/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png \
  RepitNative/Repit/Resources/Assets.xcassets/AppIcon.appiconset/
```

### Widget & deep link (Step 8)

1. Run the app on a simulator or device, finish at least one practice session (so stats sync).
2. Long-press the home screen → **Add Widget** → Repit practice widget.
3. Tap the widget — the app should open via `repit://practice?start=1` and start a session (or show the paywall if you are out of free sessions).

To test the URL without the widget:

```bash
xcrun simctl openurl booted 'repit://practice?start=1'
```

App Group + signing details: [docs/ios-widget-setup.md](../docs/ios-widget-setup.md).

### Unit tests (Step 9)

Logic tests live in **`RepitTests`** (parity with root `npm run verify`).

```bash
cd RepitNative
xcodebuild test -project Repit.xcodeproj -scheme Repit \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Or in Xcode: **Product → Test** (⌘U).

### RevenueCat (optional for local runs)

Without an API key, purchases are **simulated** (same idea as the Capacitor dev mode).

1. Copy `Secrets.xcconfig.example` → `Secrets.xcconfig` and set `REVENUECAT_IOS_API_KEY`
2. Xcode → **Repit** project → **Info** → **Configurations** → assign `Secrets.xcconfig` to Debug/Release (or set the build setting on the **Repit** target)
3. Introductory offer length in App Store Connect should be **3 days** (`INTRODUCTORY_TRIAL_DAYS` / `RepitSubscription.introductoryTrialDays`)

## Layout

```
Repit/
  App/           RepitApp, RootView, DeepLinkRouter
  Services/      WidgetDataStore, subscriptions, reminders, …
  DesignSystem/  RepitTheme, Haptics (later)
  Models/        SwiftData @Model types
  Persistence/   Model container + bootstrap
  Features/      (added step-by-step)
```

See [docs/repit-native-migration.md](../docs/repit-native-migration.md) for the full build order and [docs/ux-navigation.md](../docs/ux-navigation.md) for screen flow.
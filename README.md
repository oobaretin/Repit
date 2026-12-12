# Repit

A calm repetition timer for japa mantra, mala counting, and breath rounds — **private, on-device, no account.**

## iOS app (primary) — Repit Native

**SwiftUI · iOS 17+ · SwiftData**

Native source lives in **[`RepitNative/`](RepitNative/README.md)**. This is the target for TestFlight and the App Store (v **2.0.0**).

```bash
open RepitNative/Repit.xcodeproj
```

1. Scheme **Repit** → iPhone Simulator or device  
2. **Signing & Capabilities** → your team (Debug: `com.oobaretin.repit.native.dev`)  
3. **Run** (⌘R) · **Test** (⌘U) for unit tests  

Full setup (RevenueCat, widget, deep links): [RepitNative/README.md](RepitNative/README.md) · [docs/repit-native-migration.md](docs/repit-native-migration.md) · [docs/ux-navigation.md](docs/ux-navigation.md)

## Features (native v2)

- Repetition timer with presets **27 / 54 / 108 / 1000**
- Tick sound: **Mala** (warm bead each rep)
- Haptics, practice mode (focus lock), Face ID app lock
- Onboarding tap-along · **3 free sessions** · **3-day** intro trial (RevenueCat)
- Streaks, session history, home-screen **widget** (`repit://practice?start=1`)
- Daily practice **local reminders**

## Legacy — Capacitor + React

The **`ios/`** Capacitor shell and Vite web app are **deprecated** for new work but kept for reference and browser QA.

```bash
npm install
npm run dev          # web preview (localhost:3000)
npm run build:ios    # legacy Capacitor sync
npm run open:ios     # ios/App/App.xcworkspace
```

See **[docs/capacitor-legacy.md](docs/capacitor-legacy.md)** and **[ios/DEPRECATED.md](ios/DEPRECATED.md)**.

### Node on this machine

If `node` is not on your PATH:

```bash
export PATH="$HOME/Repeat2/.tools/node-v22.17.0-darwin-x64/bin:$PATH"
```

### Legacy iOS build (Capacitor)

```bash
source scripts/ios-env.sh   # if Xcode is not in /Applications
npm run build:ios
npm run open:ios
```

## Shared assets & docs

| Resource | Location |
|----------|----------|
| App icon / brand | [`brand/`](brand/README.md) — `npm run generate:icons` (legacy sync) |
| App Store copy | [docs/app-store-copy.md](docs/app-store-copy.md) |
| Submit checklist | [docs/app-store-submit-checklist.md](docs/app-store-submit-checklist.md) |
| Screenshots | [docs/screenshot-guide.md](docs/screenshot-guide.md) |
| Privacy policy | [https://oobaretin.github.io/Repit/](https://oobaretin.github.io/Repit/) |
| QA | [docs/qa-test-report.md](docs/qa-test-report.md) |

### Logic verification

```bash
npm run verify              # Capacitor-era script (28 checks)
# Native parity: RepitNative → Product → Test (⌘U)
```

## App identity

| Field | Value |
|-------|-------|
| **App name** | Repit |
| **Bundle ID (store)** | `com.repit.app` |
| **Bundle ID (native debug)** | `com.oobaretin.repit.native.dev` |
| **Category** | Health & Fitness |

## Versions

| Stack | Version | Notes |
|-------|---------|-------|
| **Repit Native** | **2.0.0** | SwiftUI — primary |
| Capacitor + web | 1.1.0 | Legacy (`package.json`) |
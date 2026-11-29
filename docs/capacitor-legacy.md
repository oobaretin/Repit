# Capacitor + React stack (legacy)

**Status:** Deprecated for **new iOS work**. The shipping target is **[Repit Native](../RepitNative/README.md)** (SwiftUI, iOS 17+, SwiftData).

This tree remains in the repo for:

- Reference while finishing App Store cutover
- Browser-based QA (`npm run qa:browser`)
- Shared docs, privacy site sync, and `scripts/verify-core-flows.mjs`

## What to use instead

| Task | Use |
|------|-----|
| Run / ship iOS app | `RepitNative/Repit.xcodeproj` — see [RepitNative/README.md](../RepitNative/README.md) |
| Migration checklist | [repit-native-migration.md](repit-native-migration.md) |
| Widget (native) | `RepitNative/RepitWidget/` |
| Widget (legacy Capacitor) | [ios-widget-setup.md](ios-widget-setup.md) |

## Legacy iOS (Capacitor) commands

Still works if you need to compare behavior:

```bash
npm install
npm run build:ios
npm run open:ios   # opens ios/App/App.xcworkspace
```

Open **`ios/App/App.xcworkspace`** (not `.xcodeproj`). Signing notes: [ios-local-signing.md](ios-local-signing.md).

## Web dev server

The Vite app is **not** the product direction for iOS v2, but useful for fast UI checks:

```bash
npm run dev
```

## Removal timeline

No hard delete until:

1. Native build is on TestFlight / App Store
2. Widget + subscription flows verified on device with production bundle IDs
3. You explicitly choose to archive or remove `ios/`, `components/`, and Capacitor dependencies

Until then, treat Capacitor as **frozen** — bug fixes only if they block store compliance.
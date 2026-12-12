# Repit Native — week-before-submit checklist

Ordered steps for shipping **Repit 2.0** (`RepitNative/Repit.xcodeproj`, scheme **Repit**, bundle **`com.repit.app`**). Complete in sequence where possible.

**Related docs:** [app-store-copy.md](./app-store-copy.md) · [revenuecat-setup.md](./revenuecat-setup.md) · [qa-test-report.md](./qa-test-report.md) · [screenshot-guide.md](./screenshot-guide.md)

---

## 1. Enroll in the Apple Developer Program

Pay the annual fee and wait until the account status is **Active**.

Without this you cannot use TestFlight, production signing for `com.repit.app`, or full sandbox IAP testing.

---

## 2. App Store Connect — app record

Create **Repit** with:

| Field | Value |
|-------|--------|
| Bundle ID | `com.repit.app` |
| Category | Health & Fitness |
| Privacy Policy URL | https://oobaretin.github.io/Repit/ |
| Support URL | See [app-store-copy.md](./app-store-copy.md#urls) |

---

## 3. Subscriptions + RevenueCat (Release)

1. **App Store Connect:** subscription group; products **annual** / **monthly** with **3-day** introductory offer; prices **$24.99** / **$4.99** (match [subscription-plan.md](./subscription-plan.md)).
2. **RevenueCat:** entitlement `premium`, current offering, packages linked to product IDs `com.repit.app.premium.annual` and `com.repit.app.premium.monthly`.
3. **Xcode Release:** copy [Secrets.xcconfig.example](../RepitNative/Secrets.xcconfig.example) → `RepitNative/Secrets.xcconfig`, set `REVENUECAT_IOS_API_KEY`, attach to Debug/Release ([RepitNative/README.md](../RepitNative/README.md)).
4. **Smoke test:** archive or run Release on device; paywall shows **real** plans (not preview / “Plans unavailable”).

---

## 4. Fix marketing icon (B1)

App Store requires **1024×1024** with **no alpha channel**.

- Asset: `RepitNative/Repit/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png`
- Re-export from source without transparency; verify in Xcode Organizer before upload.

---

## 5. Screenshots + listing copy

- **6.7" (1290 × 2796):** `screenshots/01–06` — recapture if needed (`npm run screenshots` or [screenshot-guide.md](./screenshot-guide.md)).
- **6.5" (optional but recommended):** second pass on iPhone 11 Pro Max simulator per screenshot guide.
- Paste **title, subtitle, description, keywords, What’s New (2.0)** from [app-store-copy.md](./app-store-copy.md).

---

## 6. App Privacy in Connect

Align answers with [app-store-copy.md](./app-store-copy.md#app-store-connect--privacy-questionnaire-summary) and the live policy [docs/index.html](./index.html).

Declare where applicable:

- **Purchases** / subscription status (Apple StoreKit + RevenueCat)
- **Identifiers** per Apple/RevenueCat questionnaire (not first-party analytics in Repit)
- Practice data **on device only**; optional **local notifications** if user enables reminders

Reconcile with [RevenueCat’s privacy documentation](https://www.revenuecat.com/docs) after the project is live.

---

## 7. Xcode Release archive

1. Open `RepitNative/Repit.xcodeproj` → scheme **Repit** → **Any iOS Device**.
2. **Signing:** team + **Release** bundle ID `com.repit.app`.
3. **Product → Archive** → **Validate App**.
4. **Widget:** confirm App Group `group.com.repit.app` in Release entitlements if widget is enabled ([ios-widget-setup.md](./ios-widget-setup.md) for native).

---

## 8. TestFlight internal pass (physical iPhone)

Upload the build and verify:

| Check | Pass |
|-------|------|
| Onboarding → 3 free sessions → paywall on session **4 start** | ☐ |
| Sandbox **purchase** + **Restore purchases** (paywall + Settings) | ☐ |
| Mala tick + haptics | ☐ |
| Settings → **Practice reminder** → notification permission (usage string present) | ☐ |
| Face ID / **Lock when leaving app** | ☐ |
| Home Screen widget after a session (if App Group configured) | ☐ |

Use sandbox Apple ID when prompted. Notes for reviewers: [app-store-copy.md](./app-store-copy.md#review-notes-for-apple).

---

## 9. Simulator QA sign-off

On **BNW Dev** (or your sim), tick the **Sim** column in [qa-test-report.md](./qa-test-report.md).

Re-run before submit if the binary changed:

```bash
npm run verify
# RepitNative → Product → Test (⌘U)
```

---

## 10. Submit for review

- Paste **Review notes** from [app-store-copy.md](./app-store-copy.md).
- Set **copyright** and age rating (**4+**).
- Submit; watch for **3.1.1** (IAP) and **5.1.1** (privacy) if metadata or purchases don’t match the build.

---

## Optional (not required for first ship)

| Item | Notes |
|------|--------|
| Crash reporting (B15) | e.g. Crashlytics / MetricKit |
| 6.5" screenshots | Only if Connect requires for your device list |
| Accessibility (B18) | Dynamic Type on `RepitTheme.Typography`; 44pt dismiss on trial banner |
| Bootstrap retry | `RootView` error state |

---

## Out of scope for native v2.0 ship

- **Capacitor** legacy app (`ios/App`, `npm run build:ios`) — reference and browser QA only
- **npm audit** on legacy Capacitor dependencies if you never ship that binary

---

**Last updated:** December 12, 2026
# Repit Native (SwiftUI) — migration plan

**Status:** Migration steps **0–10 complete**. Capacitor stack documented as legacy; root README points to `RepitNative/`.

## Decisions (locked)

| Topic | Choice |
|-------|--------|
| UI | SwiftUI, iOS 17+ |
| Persistence | SwiftData (on-device) |
| Location | `RepitNative/` (primary); Capacitor **deprecated** — see [capacitor-legacy.md](capacitor-legacy.md) |
| Web | Not shipped; Vite app kept for browser QA only |
| Data import | None |
| Sounds | Mala, Gong, Crystal, Bowl, None (parity with Capacitor) |
| App lock | Face ID / device passcode on return (same as today) |
| Subscriptions | **$24.99/year** · **$4.99/month**; **3-day** intro on both (App Store Connect) |
| EULA | [Apple Standard EULA](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/) on paywall |
| Store ship | **Native only** from here; Capacitor legacy |

## Build steps

| Step | Scope | Status |
|------|--------|--------|
| 0 | Xcode project, `RepitTheme`, SwiftData container, placeholder UI | **Done** |
| 1 | Timer engine + circle UI + audio/haptics | **Done** |
| 2 | Settings persistence | **Done** |
| 3 | Session complete, history, streaks, progress card | **Done** |
| 4 | Onboarding + 3 free sessions gate | **Done** |
| 5 | Paywall + RevenueCat | **Done** |
| 6 | Focus lock + app lock | **Done** |
| 7 | Daily reminders | **Done** |
| 8 | Widget + deep links | **Done** |
| 9 | Polish + tests | **Done** |
| 10 | Deprecate Capacitor / update root README | **Done** |

## Parity checklist (Capacitor → Native)

- [x] Timer idle / run / pause / complete (Step 1)
- [x] Presets 27 / 54 / 108 / 1000 (Step 2)
- [x] Adjust practice sheet + idle pill (Step 2; Capacitor morph optional later)
- [x] Progress on home after first session (Step 3)
- [x] Onboarding tap-along (Step 4)
- [x] 3 free sessions + paywall overlay (Step 4)
- [x] RevenueCat annual / monthly + restore (Step 5; **3-day** intro trial copy; dev sim without API key)
- [x] Focus lock + hold to exit (Step 6)
- [x] Lock on leave + unlock welcome (Step 6)
- [x] Daily local notification (Step 7)
- [x] Widget + `repit://practice?start=1` (Step 8)

### Step 8 notes

- **Deep link:** `repit://practice?start=1` — registered in `Repit/Resources/Info.plist`; handled by `DeepLinkRouter` + `TimerView.tryConsumeWidgetAutoStart`.
- **Widget target:** `RepitWidgetExtension` in `Repit.xcodeproj`; App Group `group.com.oobaretin.repit.native.dev` (Debug) / `group.com.repit.app` (Release).
- **Sync:** `WidgetDataStore` writes UserDefaults in the App Group and reloads timelines after sessions / settings changes.
- **Simulator:** Run **Repit** once, complete a session, then add the Repit widget. Tap widget → app should open and auto-start (or paywall if gated).
- **Personal Team:** Debug entitlements may omit App Groups; widget can show placeholder zeros until a paid team enables matching App Group IDs (see [ios-widget-setup.md](ios-widget-setup.md)).

### Step 9 notes

- **`RepitTests` target** — `CoreLogicTests` mirrors `scripts/verify-core-flows.mjs` (timer completion, formatting, streaks, subscription gate, deep links, focus-lock hold).
- **Run:** Xcode **Product → Test** (⌘U), or:
  ```bash
  cd RepitNative && xcodebuild test -project Repit.xcodeproj -scheme Repit \
    -destination 'platform=iOS Simulator,name=iPhone 16'
  ```
- **Polish:** `PracticeIntention.normalize` (trim + 48-char cap); richer VoiceOver label on the practice circle button.

### Step 10 notes

- Root **[README.md](../README.md)** — **Repit Native** as primary; Capacitor under “Legacy.”
- **[capacitor-legacy.md](capacitor-legacy.md)** — what stays, what to run, removal criteria.
- **[ios/DEPRECATED.md](../ios/DEPRECATED.md)** — pointer at the old Xcode workspace.
- **No code delete** — `ios/`, React, and npm scripts remain until store cutover and an explicit cleanup.

## Post-migration

**Now (no paid Developer account):** Complete [qa-test-report.md](qa-test-report.md) → **Repit Native** checklist on simulator; optional device via Personal Team debug ID.

**When Developer account is active:**

1. TestFlight from `RepitNative` (Release, `com.repit.app`).
2. Regenerate App Store screenshots from native UI.
3. After live native release, optionally archive Capacitor dependencies in a git tag.
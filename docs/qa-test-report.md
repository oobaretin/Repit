# Repit — Core Flow QA Report

**Date:** August 7, 2026  
**Version:** 1.1.0  
**Build:** `npm run build:ios` (passing)

**Tester context:** No paid Apple Developer account yet · No physical iPhone (Simulator + browser only)

**Privacy policy:** Live at [https://oobaretin.github.io/Repit/](https://oobaretin.github.io/Repit/) (verified August 7, 2026)

---

## Automated verification

Run:

```bash
npm run verify    # logic checks (28 checks)
npm run qa        # verify + browser Tier 1
npm run qa:browser  # Playwright only (requires: npx playwright install chromium)
```

**Repit Native (SwiftUI):** Same logic is covered in `RepitNative/RepitTests` — run **Product → Test** in Xcode or see `RepitNative/README.md`.

### Logic checks (`npm run verify`)

| Check | Result |
|-------|--------|
| Session completes at target reps (108) | ✓ Pass |
| Does not complete early (27 reps, 26 ticks) | ✓ Pass |
| Open count (target 0) never auto-completes | ✓ Pass |
| Minimum interval floor (100ms) | ✓ Pass |
| Duration formatting | ✓ Pass |
| Five sound options defined (4 playable + None) | ✓ Pass |
| Rep presets include 108 | ✓ Pass |
| Streak logic (today + yesterday, empty) | ✓ Pass |
| Practice intention trim + 48-char cap | ✓ Pass |
| Flower full scale at tick / constricts mid-interval | ✓ Pass |
| Reminder time parsing | ✓ Pass |
| Free session limit (3 before paywall) | ✓ Pass |
| Reminder service schedules local notifications | ✓ Pass |

**Run date:** August 7, 2026

### Browser QA (Tier 1 — Playwright)

| Check | Result |
|-------|--------|
| Idle shows target reps | ✓ Pass |
| Adjust practice sheet opens from pill | ✓ Pass |
| Settings + mantra field | ✓ Pass |
| Rep presets in settings | ✓ Pass |
| Start session → rep increments | ✓ Pass |
| Session bar hidden while running | ✓ Pass |
| Session bar visible when paused | ✓ Pass |
| Onboarding step 1 | ✓ Pass |
| Onboarding rhythm demo + tap-along (3 taps) | ✓ Pass |
| Paywall on session start after free sessions | ✓ Pass |
| Paywall lists Flower of Life | ✓ Pass |

**Run date:** August 7, 2026

---

## Shipped since last report

| Feature | Expected behavior |
|---------|-------------------|
| **Practice adjust sheet** | Idle “Adjust practice” opens bottom sheet (reps, interval, sound); full settings via link |
| **Paywall overlay** | App shell stays usable; paywall on start / “Same again” / trial banner; “Not now” dismisses |
| **Idle hierarchy** | No quick-count chips; StatusChip only when paused/complete |
| **Settings IA** | Practice-first order; empty history state; sound fold open for new users |
| **Onboarding tap-along** | Step 2: auto demo + Flower of Life + user taps circle 3× before Continue |
| **Daily reminder** | Settings → toggle + time; `@capacitor/local-notifications` schedules repeating daily alert on iOS |
| **Post-session** | Streak line + free sessions remaining; “Same practice again” for all users |
| **Flower of Life (native)** | Lite path on iOS; CSS ring sweep; full 19-circle pattern |
| **Freemium** | 3 free sessions; paywall on session 4 start |
| **App Store screenshots** | Regenerated in `screenshots/` (1290 × 2796) |

---

## Code review — expected behavior

### Timer

| Flow | Expected behavior | Code reference |
|------|-------------------|----------------|
| Start | Tap circle → `Running` (paywall if no subscription after 3 free sessions) | `App.tsx` `handleStartPauseResume` |
| Tick | Every `delay` seconds (min 0.1s), rep increments, sound + light haptic | `useMeditationTimer.ts` |
| Pause | Tap while running → `Paused`; session bar appears | same |
| Complete | At `targetReps`, completion sheet + history | `completeSession` |
| Background | App inactive while running → auto-pause | `nativeService.onAppStateChange` |

### Subscription & paywall

| Flow | Expected behavior |
|------|-------------------|
| Onboarding | 3 screens → demo + 3 taps on step 2 → **Begin practice** |
| Free tier | **3** full practice sessions before paywall |
| After free sessions | Settings/history accessible; paywall when starting session 4 |
| Dev mode | `repit-devPremium` localStorage simulates premium |

### Daily reminder

| Flow | Expected behavior |
|------|-------------------|
| Toggle off | Status: “Daily reminder off.”; pending notification cancelled |
| Toggle on + time | Persists hour/minute; status: “Daily reminder set for …” on iOS |
| Permission | System prompt on first enable; denied → “Allow notifications in Settings…” |
| Scheduled alert | Title “Time for practice”; repeats daily at chosen time |

---

## Your workflow (no iPhone, no paid account)

### Step 1 — Automated (every change)

```bash
npm run qa
```

### Step 2 — iOS Simulator (primary manual QA)

```bash
npm run build:ios && npm run open:ios
```

In Xcode: scheme **App** → **iPhone Simulator** → Personal Team on Signing (see [ios-local-signing.md](./ios-local-signing.md)) → **Product → Clean Build Folder** (⇧⌘K) → Run (⌘R).

| # | Simulator test | Pass? | Notes |
|---|----------------|-------|-------|
| 1 | App launches to timer or onboarding | ✓ Pass | |
| 2 | Onboarding: watch demo → tap circle 3× → Continue | ✓ Pass | Continue disabled until 3 taps |
| 3 | Idle: circle shows target reps; **Adjust practice** opens sheet | ✓ Pass | |
| 4 | Sheet: change reps/sound/interval → Done | ✓ Pass | |
| 5 | Start → pause → resume; session bar only when paused | ✓ Pass | |
| 6 | Complete session → celebration sheet → Done → still on timer | ✓ Pass | |
| 7 | After 3 free sessions → paywall overlay; **Not now** → settings still open | ✓ Pass | |
| 8 | Settings → daily reminder → allow notifications → **8:00 AM** | ✓ Pass | Status: “Daily reminder set for 8:00 AM.” |
| 9 | Flower + ring animation (subjective smoothness) | ✓ Pass | Acceptable in Simulator |
| 10 | Practice mode + hold-to-exit overlay | ✓ Pass | |

**Run date:** August 7, 2026 — all **10** simulator checks passed.

**Simulator limits (skip for now):** haptics, Face ID, real audio unlock edge cases, true WKWebView perf vs device, notification banner at exact fire time (scheduled; delivery not re-tested at 8:00 AM).

### Step 3 — Web dev (fast iteration)

```bash
npm run dev
```

Good for copy, layout, settings, paywall UI — not native animation parity.

---

## Repit Native (SwiftUI v2.0) — manual QA

**Project:** `RepitNative/Repit.xcodeproj` · scheme **Repit** · iOS 17+  
**Automated:** `RepitTests` / **⌘U** (or `npm run verify` for shared logic)

Use **27 reps · 0.5s** for fast passes; finish one full **108 · 1.5s** session before sign-off.

| # | Flow | Expected | Pass |
|---|------|----------|------|
| 1 | Fresh install / erase sim | Onboarding → tap-along (3 taps) → optional name | [ ] |
| 2 | First session | No paywall on session 1 start; complete sheet + streak line | [ ] |
| 3 | Free limit | Sessions 2–3 work; session 4 **start** shows paywall (3-day trial copy) | [ ] |
| 4 | DEBUG purchase | Without RevenueCat key, paywall simulates premium; unlimited sessions | [ ] |
| 5 | Timer | Start / pause / resume / complete; progress ring; circle hint text | [ ] |
| 6 | Adjust sheet | Idle pill → reps, interval, sound; link to full settings | [ ] |
| 7 | Sounds + None | Mala, Gong, Crystal, Bowl audible in sim; None = haptics only | [ ] |
| 8 | Focus lock | Auto lock on run; hold ~1.2s to exit; session not reset | [ ] |
| 9 | App lock | Settings lock on leave → welcome / Face ID on return (device for Face ID) | [ ] |
| 10 | Reminder | Toggle + time in settings; notification permission prompt | [ ] |
| 11 | Widget | After a session, add home widget; stats update; tap → `repit://practice?start=1` autostart | [ ] |
| 12 | Deep link (sim) | `xcrun simctl openurl booted 'repit://practice?start=1'` starts or paywall | [ ] |
| 13 | Background | App background → timer pauses | [ ] |

**Simulator verified (BNW Dev):** App installs and launches — November 29, 2026.

**Notes:** Personal Team may show **widget zeros** until App Group `group.com.oobaretin.repit.native.dev` is enabled ([ios-widget-setup.md](ios-widget-setup.md)).

---

## Deferred (Developer account on hold)

Paid **Apple Developer Program** enrollment is **paused for now** — focus on simulator + Personal Team debug builds until you enroll.

| Item | Blocked by |
|------|------------|
| TestFlight / App Store | Paid Apple Developer Program (on hold) |
| Sandbox IAP / RevenueCat live | Developer account |
| Home Screen widget (App Groups) | Developer account + device testing |
| Notification at fire time on device | Physical iPhone (optional Simulator re-check at 8:00 AM) |
| Tier 3 device QA (haptics, Face ID, audio) | Physical iPhone |

---

## Issues found

| # | Screen / flow | Issue | Severity | Status |
|---|---------------|-------|----------|--------|
| — | — | — | — | — |

---

## Sign-off

- [x] Automated logic verification (28 checks)
- [x] Automated browser Tier 1 (15 checks)
- [x] UX quick wins + adjust sheet + onboarding tap-along
- [x] Freemium (3 free sessions) + post-session polish
- [x] Daily reminder + local notification scheduling
- [x] Privacy policy live at GitHub Pages
- [x] App Store screenshots regenerated
- [x] Tier 2 Simulator checklist (10/10 — August 7, 2026)
- [ ] Repit Native manual QA (checklist above — in progress)
- [ ] Tier 3 device pass (blocked — no iPhone)
- [ ] Subscription sandbox (blocked — no Developer account)

**Tester:** osagie obaretin  
**Last updated:** November 29, 2026

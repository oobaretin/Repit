# Repit — Core Flow QA Report

| Stack | Version | Primary build | Last automated run |
|-------|---------|---------------|-------------------|
| **Repit Native (SwiftUI)** | **2.0.0** | `RepitNative/Repit.xcodeproj` (scheme **Repit**) | **December 12, 2026** |
| Legacy Capacitor + web | 1.1.0 | `npm run build:ios` | August 7, 2026 |

**Tester context:** No paid Apple Developer account yet · Simulator (**BNW Dev**) + browser · no physical iPhone

**Privacy policy:** Live at [https://oobaretin.github.io/Repit/](https://oobaretin.github.io/Repit/) (verified August 7, 2026)

**Design (native v2):** Liquid Glass on timer, paywall, onboarding, settings, trial banner · **Mala-only** tick (no sound picker)

---

## Automated verification

Run:

```bash
npm run verify    # logic checks (28 checks)
npm run qa        # verify + browser Tier 1
npm run qa:browser  # Playwright only (requires: npx playwright install chromium)
```

**Repit Native (SwiftUI):** Same logic in `RepitNative/RepitTests` — **Product → Test** (⌘U) on **BNW Dev**, or:

```bash
cd RepitNative
xcodebuild -scheme Repit -destination 'platform=iOS Simulator,name=BNW Dev' CODE_SIGNING_ALLOWED=NO test -only-testing:RepitTests
```

### Logic checks (`npm run verify`) — December 12, 2026

| Check | Result |
|-------|--------|
| All 28 core flows | ✓ Pass |

Includes: timer completion, free-session gate (3 then paywall), Mala-only `TickSound`, focus-lock hold 1.2s, reminder parsing, deep links, streaks.

### `RepitTests` / `CoreLogicTests` — December 12, 2026

| Check | Result |
|-------|--------|
| All `CoreLogicTests` cases | ✓ **TEST SUCCEEDED** (BNW Dev) |

15 XCTest methods (subset mirrors verify; timer/streak/gate/sound/reminder/deep link).

### Logic checks — November 29, 2026 (native pre-flight)

| Check | Result |
|-------|--------|
| All 28 core flows | ✓ Pass |

### Logic checks — August 7, 2026 (legacy baseline)

| Check | Result |
|-------|--------|
| Session completes at target reps (108) | ✓ Pass |
| Does not complete early (27 reps, 26 ticks) | ✓ Pass |
| Open count (target 0) never auto-completes | ✓ Pass |
| Minimum interval floor (100ms) | ✓ Pass |
| Duration formatting | ✓ Pass |
| Mala-only tick sound | ✓ Pass |
| Rep presets include 108 | ✓ Pass |
| Streak logic (today + yesterday, empty) | ✓ Pass |
| Practice intention trim + 48-char cap | ✓ Pass |
| Flower full scale at tick / constricts mid-interval | ✓ Pass (legacy web) |
| Reminder time parsing | ✓ Pass |
| Free session limit (3 before paywall) | ✓ Pass |
| Reminder service schedules local notifications | ✓ Pass |

### Browser QA (Tier 1 — Playwright, legacy web)

| Check | Result |
|-------|--------|
| Idle shows target reps | ✓ Pass |
| Adjust practice sheet opens from pill | ✓ Pass |
| Settings + mantra field | ✓ Pass |
| Start session → rep increments | ✓ Pass |
| Onboarding tap-along (3 taps) | ✓ Pass |
| Paywall after free sessions | ✓ Pass |

**Run date:** August 7, 2026 · Web stack may still list multiple sounds; **native ship is Mala-only.**

---

## Shipped since last report (Dec 2026)

| Feature | Expected behavior |
|---------|-------------------|
| **Liquid Glass** | Glass cards on progress/adjust/paywall; timer ring glow + continuous progress; onboarding + settings glass surfaces |
| **Mala-only audio** | No sound picker in Adjust or Settings; always `mala.mp3` each rep |
| **UX navigation** | Header **gear** → Settings; **Progress** card → Settings; session history at top of Settings ([ux-navigation.md](./ux-navigation.md)) |
| **Paywall polish** | Plan cards, legal footer links, 3-day trial CTA copy |
| **SPM / RevenueCat** | Pin **5.105.0**; `scripts/diagnose-repit-native-spm.sh` if Xcode loses package |
| **Practice adjust sheet** | Reps, interval, haptics; link to full settings |
| **Freemium** | 3 free sessions; paywall on session 4 **start** |
| **Daily reminder** | Settings toggle + time; local notifications on enable |

---

## Code review — native expected behavior

### Timer

| Flow | Expected behavior | Code reference |
|------|-------------------|----------------|
| Start | Tap circle → running (paywall if `!canStartSession` after 3 free) | `TimerView`, `SubscriptionAccess` |
| Tick | Every `intervalSeconds` (min 0.1s), rep + Mala sound + optional haptic | `TimerViewModel`, `TickSoundPlayer` |
| Ring UI | Smooth progress + glow while running; Reduce Motion → static progress | `TimerCircleView`, `TimerViewModel.continuousProgress` |
| Pause / resume | Tap circle; session bar when paused | `TimerViewModel` |
| Complete | Target reps → session complete overlay | `SessionCompleteView` |
| Background | Inactive while running → pause | scene phase handling in timer |

### Subscription & paywall

| Flow | Expected behavior |
|------|-------------------|
| Onboarding | Multi-step → rhythm demo + **3 taps** on step 2 → optional name → **Begin practice** |
| Free tier | 3 completed-session **starts** before paywall on next start |
| Paywall copy | 3-day trial, $24.99/yr & $4.99/mo, Privacy + Apple EULA links |
| DEBUG | No RevenueCat key → simulate purchase; orange preview banner when applicable |
| Trial reminder | Premium in trial → dismissible glass banner on home |

### Adjust & settings

| Flow | Expected behavior |
|------|-------------------|
| Adjust | Presets, custom reps, interval, haptics toggle — **no sound row** |
| Settings | Glass rows; recent sessions; mantra; haptics; focus/app lock; reminder; restore |
| History detail | Reps · interval · duration (or legacy sound label on old rows) |

---

## Your workflow (no iPhone, no paid account)

### Step 1 — Automated (every native change)

```bash
npm run verify
cd RepitNative && xcodebuild -scheme Repit -destination 'platform=iOS Simulator,name=BNW Dev' CODE_SIGNING_ALLOWED=NO test -only-testing:RepitTests
```

### Step 2 — iOS Simulator (primary manual QA)

Open `RepitNative/Repit.xcodeproj` → scheme **Repit** → **BNW Dev** → Run (⌘R).  
Signing: Personal Team per [ios-local-signing.md](./ios-local-signing.md) if needed.

Use **27 reps · 0.5s** for fast passes; one **108 · 1.5s** session before release sign-off.

---

## Repit Native (SwiftUI v2.0) — manual QA checklist

**Automated baseline:** `npm run verify` ✓ Dec 12 · `RepitTests` ✓ Dec 12 · **Sim column = your sign-off**

### Monetization copy (static + one sim tap)

| Check | Source | Auto | Sim |
|-------|--------|------|-----|
| 3-day trial in titles / CTA | `RepitSubscription.introductoryTrialDays` (= 3) | ✓ | [ ] confirm on paywall |
| Plan detail “3 days free…” | `PaywallPlan.detail` | ✓ | [ ] |
| Prices $24.99 / $4.99 | `PaywallPlan.priceLabel` | ✓ | [ ] |
| Privacy link opens | `RepitSubscription.privacyPolicyURL` | ✓ | [ ] tap footer |
| Terms (Apple Standard EULA) | `RepitSubscription.termsOfUseURL` | ✓ | [ ] tap footer |
| After 3 free sessions subtitle | `trialAfterFreeSessionsSubtitle` | ✓ | [ ] session 4 start |
| DEBUG simulate purchase | `SubscriptionService` dev mode + banner | ✓ | [ ] tap trial CTA |

### Core flows (1–13)

| # | Flow | Expected | Auto | Sim |
|---|------|----------|------|-----|
| 1 | Fresh install / erase sim | Onboarding glass card + tap-along (3 taps) → optional name | — | [ ] |
| 2 | First session | No paywall on session 1 start; complete sheet + streak | gate ✓ | [ ] |
| 3 | Free limit | Sessions 2–3 OK; session 4 **start** → paywall (3-day copy) | gate ✓ | [ ] |
| 4 | DEBUG purchase | Simulate premium → unlimited sessions | ✓ | [ ] |
| 5 | Timer | Start / pause / resume / complete; ring animates + glow when running | timer ✓ | [ ] |
| 6 | Adjust sheet | Reps, interval, haptics only — **no sound picker** | Mala enum ✓ | [ ] |
| 7 | Mala tick | Audible each rep in sim (Mac volume up) | Mala only ✓ | [ ] |
| 8 | Haptics | Light tap each rep when enabled in settings | — | [ ] subjective |
| 9 | Focus lock | Auto on run; hold ~1.2s to exit; count preserved | 1.2s ✓ | [ ] |
| 10 | App lock | Lock when leaving → welcome / unlock on return | — | [ ] Face ID on device |
| 11 | Reminder | Settings glass rows; toggle + time; permission string | parsing ✓ | [ ] |
| 12 | Navigation | Gear + Progress card → Settings; history at top | doc ✓ | [ ] |
| 13 | Deep link | `repit://practice?start=1` starts or paywall | parse ✓ | [ ] |
| 14 | Background | App background while running → pauses | — | [ ] |
| 15 | Widget | Home widget shows reps/interval/Mala after session | — | [ ] may show zeros without App Group |
| 16 | Trial banner | In trial: glass banner; dismiss **X** hides until relaunch logic | — | [ ] DEBUG trial |

### Liquid Glass visual pass (17–22) — subjective, BNW Dev

| # | Surface | Pass criteria | Sim |
|---|---------|---------------|-----|
| 17 | Timer circle | Frosted plate, accent glow scales with progress, count legible | [ ] |
| 18 | Progress / Adjust pills | Glass cards; readable on dark background | [ ] |
| 19 | Paywall | Glow backdrop, selectable plan cards, CTA shadow, legal footer glass | [ ] |
| 20 | Onboarding | Top glow, copy in glass card; mini circle matches timer; lock preview glass | [ ] |
| 21 | Settings | Per-row glass; section headers; scroll on long history | [ ] |
| 22 | Session complete | Glass celebration card (if shown this build) | [ ] |
| 23 | Reduce Motion | Onboarding + timer: no jarring motion; ring still usable | [ ] |

**Accessibility spot-check:** VoiceOver labels on circle and paywall CTA; Dynamic Type does not clip paywall title (optional).

**Quick sim commands**

```bash
# Erase for flow #1 (pick device UUID: xcrun simctl list devices)
xcrun simctl erase <DEVICE_UUID>

# Deep link (booted simulator)
xcrun simctl openurl booted 'repit://practice?start=1'
```

---

## Legacy Capacitor — simulator checklist (reference)

August 7, 2026 — **10/10** on scheme **App** (not primary ship). Keep for parity only.

---

## Deferred (Developer account on hold)

| Item | Blocked by |
|------|------------|
| TestFlight / App Store | Paid Apple Developer Program |
| Sandbox IAP / live RevenueCat | Developer account |
| Home Screen widget (App Groups) | Developer account + [ios-widget-setup.md](ios-widget-setup.md) |
| Notification at exact fire time | Device optional |
| Tier 3 (Face ID, haptics fidelity) | Physical iPhone |

---

## Issues found

| # | Screen / flow | Issue | Severity | Status |
|---|---------------|-------|----------|--------|
| — | — | — | — | — |

*Log new issues above during sim walk; attach screenshot + build hash.*

---

## Sign-off

- [x] Automated logic verification (28 checks) — **December 12, 2026**
- [x] `RepitTests` / `CoreLogicTests` on BNW Dev — **December 12, 2026**
- [x] Automated browser Tier 1 (legacy web)
- [x] Native: Mala-only + UX navigation + Liquid Glass (steps 1–4) — code complete
- [x] QA checklist expanded (flows 1–16 + Liquid Glass 17–23) — **Step 5 doc**
- [ ] Repit Native **sim column** checked off (tester)
- [ ] Tier 3 device pass (blocked — no iPhone)
- [ ] Subscription sandbox (blocked — no Developer account)

**Tester:** osagie obaretin  
**Last updated:** December 12, 2026
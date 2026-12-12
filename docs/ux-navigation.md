# Repit Native — UX navigation

**Principle:** One calm home screen (timer). No tab bar. Secondary flows use **sheets** and **full-screen overlays**.

## Home (`TimerView`)

| Element | Action |
|---------|--------|
| Circle | Start · pause · resume · complete practice |
| **Progress** card (after first session) | Opens **Settings** (recent sessions at top) |
| **Adjust practice** pill | Quick sheet: reps, interval, haptics (Mala tick is fixed) |
| Header **gear** (idle / paused) | **Settings** |
| Header **lock** (session active) | Enter practice mode (focus lock) |

## Sheets

| Sheet | Contents |
|-------|----------|
| **Adjust practice** | Presets, interval, haptics; link to reminder / lock / subscription |
| **Settings** | Recent sessions, mantra, haptics, focus & app lock, reminder, restore purchases |

## Overlays (same window, no push)

| Overlay | When |
|---------|------|
| Session complete | After target reps |
| Paywall | After free sessions or trial / subscribe |
| Focus lock | During practice mode |

## App root (`RootView`)

Onboarding → optional unlock welcome → `TimerView`.

## Deep links

`repit://practice?start=1` — open home and auto-start if entitled.

## Do not add without product review

- Bottom tab bar
- Separate “Stats” app section outside Settings
- Hamburger / multi-level drawer

When adding a feature, prefer **one new row in Settings** or **one section in Adjust**, not a new top-level destination.
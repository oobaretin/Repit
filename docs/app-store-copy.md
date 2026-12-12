# Repit — App Store Copy

Use this when creating the listing in App Store Connect.  
**Bundle ID:** `com.repit.app` · **Category:** Health & Fitness · **Version:** 2.0.0 (native `MARKETING_VERSION`)

---

## App Name

**Repit**

(30 characters max — current: 5)

---

## Subtitle

**Japa Mantra & Mala Timer**

(30 characters max — current: 24)

**Alternate (broader):**

**Mindfulness Repetition Timer**

---

## Monetization

**Model:** Free download · **3 free practice sessions** · **3-day free trial** · **$24.99/year** or **$4.99/month** after trial.

Full plan, onboarding, and paywall copy: [subscription-plan.md](./subscription-plan.md).

---

## Promotional Text

Optional. Can be updated without a new app review.

> Count japa, mala rounds, and breath reps with a calm timer. 108 presets, focus lock, streaks, and a Home Screen widget. Try three sessions free.

(158 characters)

---

## Description

```
Repit is a minimal japa and mala timer for mantra practice, breath counting, and any repetition-based mindfulness routine.

Try three practice sessions free. After that, start a 3-day free trial — then choose annual ($24.99/year) or monthly ($4.99/month). Cancel anytime in your Apple ID subscription settings.

Set your target — 27, 54, 108, 1000, or any count — tap Start, and follow the breathing circle. Each rep brings a gentle Mala tick and optional haptic tap so you can stay present without watching the screen.

FEATURES

• Japa & mala timer — traditional presets (27, 54, 108, 1000) or any custom count
• Breathing circle — visual rhythm synced to your interval
• Mala tick — warm bead sound each rep
• Haptic feedback — light tap on each repetition (iPhone), optional in settings
• Focus lock — hide controls during a session; hold to unlock when needed
• Practice tracking — session history, day streaks, and lifetime stats on your device
• Home Screen widget — streak and weekly reps at a glance
• Daily reminder — optional local notification at a time you choose
• Privacy first — no account required; Face ID app lock stays on your device

SUBSCRIPTION

Repit requires a subscription after three free practice sessions (then a 3-day trial when you subscribe). Payment is charged to your Apple ID. Subscriptions renew automatically unless canceled at least 24 hours before the end of the current period. Manage subscriptions in Settings → Apple ID → Subscriptions.

WHO IT'S FOR

• Japa mantra meditation
• Mala bead counting — digital mala when beads aren't at hand
• 108-round practice and traditional counts
• Affirmation and breath counting
• Any repetition-based mindfulness routine

Repit stays out of your way: dark, elegant, and designed for uninterrupted practice.

Questions or feedback? Contact us through the support link in the listing.
```

(~1,400 characters — well under the 4,000 limit)

---

## Keywords

Apple allows up to **100 characters**. No spaces after commas. Do not repeat words from the app name or subtitle.

```
japa,mala,mantra,108,meditation,breath,beads,count,repetition,timer,focus,calm,widget
```

(96 characters)

**Alternate set** (swap if you A/B test later):

```
mantra,meditation,timer,breath counting,mala beads,affirmation,japa,108,repetition,focus,calm
```

---

## What's New (Version 2.0)

```
Repit 2.0 is a native SwiftUI app built for iOS — faster, calmer, and still fully private on your device.

• Native timer with Liquid Glass design and smooth practice circle
• Mala tick sound on every rep
• Three free sessions, then 3-day trial — annual or monthly subscription
• Onboarding tap-along, focus lock, Face ID app lock, daily reminders
• Session history and streaks in Settings; Home Screen widget support
```

---

## URLs

| Field | Value |
|-------|--------|
| **Privacy Policy URL** | `https://oobaretin.github.io/Repit/` |
| **Support URL** | `https://github.com/oobaretin/Repit/issues` |
| **Marketing URL** | *(optional)* `https://github.com/oobaretin/Repit` |
| **Terms of Use (EULA)** | `https://www.apple.com/legal/internet-services/itunes/dev/stdeula/` |

Update the privacy URL if you use a custom domain later.

---

## App Store Connect — Privacy Questionnaire (summary)

**Align answers with [docs/index.html](./index.html) (live privacy policy).** When unsure, match RevenueCat’s current App Store data disclosure guidance.

| Data type | Collected? | Linked to user? | Used for tracking? | Notes |
|-----------|------------|-----------------|-------------------|--------|
| Contact info | No | — | — | No account |
| Health & fitness | No* | — | — | *Practice counts stored **locally only** |
| Financial info (payment card) | No | — | — | Apple processes payments |
| Purchases | Yes** | Often **Not linked** per Apple categories | No | **StoreKit + RevenueCat** for entitlement checks |
| Location | No | — | — | — |
| User content | No*** | — | — | ***Mantra/intention **on device only** |
| Identifiers | Yes** | Per Apple / RC questionnaire | No | Device/purchase identifiers via Apple & RevenueCat when subscribing |
| Usage data / analytics | No† | — | — | †No first-party analytics SDK in Repit |
| Diagnostics | No | — | — | No crash SDK in current build |
| Notifications | Optional | On device | No | Local reminders only if user enables |

**Subscriptions:** Payment and billing are handled by Apple. Repit does not store card details. Subscription status is checked on-device via StoreKit and RevenueCat.

**Face ID:** Used for optional app unlock only; processed on-device via iOS.

**After you configure RevenueCat:** Reconcile the **Purchases** / **Identifiers** rows in App Store Connect with RevenueCat’s privacy dashboard — we do not operate a first-party backend.

---

## Age Rating

Expect **4+** — no restricted content, no social features, no user-generated content shared online.

---

## Copyright

`© 2026 [Your Name or Legal Entity]`

Replace with your legal name before submission.

---

## Review Notes (for Apple)

Optional field when submitting:

```
Repit is a japa and mala repetition timer. No login or demo account is required.

Subscriptions: complete onboarding → tap "Begin practice" → finish three free sessions → paywall on session 4 start → "Start 3-day free trial" → sandbox Apple ID when prompted.
Products: com.repit.app.premium.annual and com.repit.app.premium.monthly (3-day introductory offer each).
Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy: https://oobaretin.github.io/Repit/
Restore purchases: paywall and Settings → Subscription.

Daily reminder: Settings → Practice reminder → iOS notification permission when enabled.

Home Screen widget: complete a session → add Repit widget from the gallery. Release builds use App Group group.com.repit.app for widget stats.

Face ID lock: Settings → Lock when leaving app → return to app to unlock.
Focus lock: start a session → controls hide → hold unlock ~1.2s at bottom.

Practice data stays on device (SwiftData); widget reads summary via App Group only.
```
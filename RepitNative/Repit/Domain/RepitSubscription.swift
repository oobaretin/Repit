import Foundation

enum RepitSubscription {
    static let freeSessionLimit = 3
    /// Introductory offer length — must match App Store Connect + RevenueCat.
    static let introductoryTrialDays = 3

    static let entitlementPremium = "premium"
    static let productAnnual = "com.repit.app.premium.annual"
    static let productMonthly = "com.repit.app.premium.monthly"

    static let privacyPolicyURL = URL(string: "https://oobaretin.github.io/Repit/")!
    /// Apple Standard License Agreement for apps (App Store).
    static let termsOfUseURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    static var trialButtonTitle: String { "Start \(introductoryTrialDays)-day free trial" }

    static var trialPaywallTitle: String { "Start your \(introductoryTrialDays)-day free trial" }

    static var trialPaywallSubtitle: String {
        "Full access to Repit. Cancel anytime before the trial ends."
    }

    static var trialAfterFreeSessionsSubtitle: String {
        "You’ve practiced 3 times with Repit. Start a \(introductoryTrialDays)-day free trial to keep your streak, history, and daily practice."
    }

    static let onboardingSteps: [OnboardingStepContent] = [
        OnboardingStepContent(
            headline: "Japa & mala, simplified",
            body: "Repit is a calm timer for japa mantra, mala counting, and breath rounds. Set your reps — 27, 54, 108, or any count — and follow the circle."
        ),
        OnboardingStepContent(
            headline: "Feel the rhythm",
            body: "Watch a few reps, then tap the circle three times yourself. This is how practice feels in Repit."
        ),
        OnboardingStepContent(
            headline: "Private by design",
            body: "No account required. Your settings and session stats stay on your device. Optional Face ID when you return.",
            namePrompt: "What should we call you?",
            nameHint: "Optional — stored only on your device."
        ),
    ]

    static let subscriptionLegal =
        "Payment will be charged to your Apple ID account at the confirmation of purchase or at the end of the free trial. Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Manage or cancel in Settings → Apple ID → Subscriptions."

    static let paywallFeatures = [
        "Unlimited sessions, history & streaks",
        "Focus lock, tick sounds & Flower of Life breath",
        "Mantra, haptics & custom presets",
        "Everything on your device — no account",
    ]
}

struct OnboardingStepContent {
    let headline: String
    let body: String
    var namePrompt: String?
    var nameHint: String?
}
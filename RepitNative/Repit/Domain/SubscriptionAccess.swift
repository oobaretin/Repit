import Foundation

enum SubscriptionAccess {
    static func freeSessionsRemaining(totalSessions: Int) -> Int {
        max(0, RepitSubscription.freeSessionLimit - totalSessions)
    }

    static func hasFreeAccess(isPremium: Bool, totalSessions: Int) -> Bool {
        isPremium || totalSessions < RepitSubscription.freeSessionLimit
    }

    static func requiresPaidSubscription(isPremium: Bool, totalSessions: Int) -> Bool {
        !hasFreeAccess(isPremium: isPremium, totalSessions: totalSessions)
    }

    /// Paywall copy variant right after the user uses all free sessions.
    static func showPostFreeSessionPaywallCopy(
        totalSessions: Int,
        everPremium: Bool,
        isPremium: Bool
    ) -> Bool {
        requiresPaidSubscription(isPremium: isPremium, totalSessions: totalSessions)
            && totalSessions == RepitSubscription.freeSessionLimit
            && !everPremium
    }
}
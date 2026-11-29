import Foundation

enum PaywallPlan: String, CaseIterable, Identifiable {
    case annual
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .annual: return "Annual"
        case .monthly: return "Monthly"
        }
    }

    var priceLabel: String {
        switch self {
        case .annual: return "$24.99 / year"
        case .monthly: return "$4.99 / month"
        }
    }

    var detail: String {
        let days = RepitSubscription.introductoryTrialDays
        switch self {
        case .annual: return "\(days) days free, then $24.99/year · Less than $2.10/month"
        case .monthly: return "\(days) days free, then $4.99/month"
        }
    }

    var badge: String? {
        self == .annual ? "Best value" : nil
    }
}
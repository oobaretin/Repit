import Foundation

enum SubscriptionConfig {
    /// Set via Xcode build setting `REVENUECAT_IOS_API_KEY` → Info.plist `RevenueCatAPIKey`.
    static var revenueCatAPIKey: String? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
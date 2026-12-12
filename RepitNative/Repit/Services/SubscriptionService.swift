import Foundation
import Observation
import RevenueCat
import SwiftData

struct SubscriptionPurchaseResult {
    let success: Bool
    var errorMessage: String?
    var userCancelled: Bool = false
}

@Observable
@MainActor
final class SubscriptionService {
    static let shared = SubscriptionService()

    private(set) var trialDaysLeft: Int?
    private(set) var devMode = false
    private(set) var isConfigured = false

    private let devPremiumKey = "repit-native-devPremium"

    private init() {}

    func configureIfNeeded() {
        guard !isConfigured else { return }

        guard let apiKey = SubscriptionConfig.revenueCatAPIKey else {
            #if DEBUG
            devMode = true
            #else
            devMode = false
            #endif
            isConfigured = true
            return
        }

        devMode = false
        #if DEBUG
        Purchases.logLevel = .warn
        #endif
        Purchases.configure(withAPIKey: apiKey)
        isConfigured = true
    }

    func sync(settings: PracticeSettings, modelContext: ModelContext) async {
        configureIfNeeded()

        #if DEBUG
        if devMode {
            let premium = UserDefaults.standard.bool(forKey: devPremiumKey)
            settings.isPremium = premium
            if premium { settings.everPremium = true }
            trialDaysLeft = nil
            SettingsStore.save(modelContext)
            return
        }
        #endif

        guard SubscriptionConfig.revenueCatAPIKey != nil else { return }

        do {
            let info = try await Purchases.shared.customerInfo()
            apply(customerInfo: info, to: settings, modelContext: modelContext)
        } catch {
            #if DEBUG
            assertionFailure("RevenueCat customerInfo failed: \(error)")
            #endif
        }
    }

    func purchase(plan: PaywallPlan, settings: PracticeSettings, modelContext: ModelContext) async -> SubscriptionPurchaseResult {
        configureIfNeeded()

        #if DEBUG
        if devMode {
            UserDefaults.standard.set(true, forKey: devPremiumKey)
            settings.isPremium = true
            settings.everPremium = true
            trialDaysLeft = RepitSubscription.introductoryTrialDays
            SettingsStore.save(modelContext)
            return SubscriptionPurchaseResult(success: true)
        }
        #endif

        guard SubscriptionConfig.revenueCatAPIKey != nil else {
            return SubscriptionPurchaseResult(
                success: false,
                errorMessage: "Purchases are not available. Try again later."
            )
        }

        do {
            let offerings = try await Purchases.shared.offerings()
            guard let current = offerings.current else {
                return SubscriptionPurchaseResult(success: false, errorMessage: "Plans unavailable. Try again later.")
            }

            let package: Package?
            switch plan {
            case .annual:
                package = current.annual ?? current.availablePackages.first { $0.storeProduct.productIdentifier == RepitSubscription.productAnnual }
            case .monthly:
                package = current.monthly ?? current.availablePackages.first { $0.storeProduct.productIdentifier == RepitSubscription.productMonthly }
            }

            guard let package else {
                return SubscriptionPurchaseResult(success: false, errorMessage: "Plans unavailable. Try again later.")
            }

            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled {
                return SubscriptionPurchaseResult(success: false, userCancelled: true)
            }

            apply(customerInfo: result.customerInfo, to: settings, modelContext: modelContext)
            let isPremium = settings.isPremium
            return SubscriptionPurchaseResult(
                success: isPremium,
                errorMessage: isPremium ? nil : "Purchase completed but premium access was not granted."
            )
        } catch {
            return SubscriptionPurchaseResult(success: false, errorMessage: error.localizedDescription)
        }
    }

    func restore(settings: PracticeSettings, modelContext: ModelContext) async -> SubscriptionPurchaseResult {
        configureIfNeeded()

        #if DEBUG
        if devMode {
            if UserDefaults.standard.bool(forKey: devPremiumKey) {
                settings.isPremium = true
                settings.everPremium = true
                SettingsStore.save(modelContext)
                return SubscriptionPurchaseResult(success: true)
            }
            return SubscriptionPurchaseResult(success: false, errorMessage: "No purchases to restore in preview mode.")
        }
        #endif

        guard SubscriptionConfig.revenueCatAPIKey != nil else {
            return SubscriptionPurchaseResult(
                success: false,
                errorMessage: "Restore is not available. Try again later."
            )
        }

        do {
            let info = try await Purchases.shared.restorePurchases()
            apply(customerInfo: info, to: settings, modelContext: modelContext)
            if settings.isPremium {
                return SubscriptionPurchaseResult(success: true)
            }
            return SubscriptionPurchaseResult(success: false, errorMessage: "No active subscription found.")
        } catch {
            return SubscriptionPurchaseResult(success: false, errorMessage: error.localizedDescription)
        }
    }

    private func apply(customerInfo: CustomerInfo, to settings: PracticeSettings, modelContext: ModelContext) {
        let entitlement = customerInfo.entitlements[RepitSubscription.entitlementPremium]
        let isActive = entitlement?.isActive == true
        settings.isPremium = isActive
        if isActive {
            settings.everPremium = true
        }

        if let entitlement, isActive {
            let period = entitlement.periodType
            if period == .trial || period == .intro {
                trialDaysLeft = daysUntil(expirationDate: entitlement.expirationDate)
            } else {
                trialDaysLeft = nil
            }
        } else {
            trialDaysLeft = nil
        }

        SettingsStore.save(modelContext)
    }

    private func daysUntil(expirationDate: Date?) -> Int? {
        guard let expirationDate else { return nil }
        let seconds = expirationDate.timeIntervalSinceNow
        guard seconds > 0 else { return 0 }
        return max(0, Int(ceil(seconds / 86_400)))
    }
}
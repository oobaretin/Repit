import Foundation
import LocalAuthentication

enum AppLockService {
    /// Face ID / Touch ID available (device passcode may still unlock via `authenticate`).
    static func biometricAvailable() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    static func authenticate() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Unlock Repit"
            )
        } catch {
            return false
        }
    }
}

enum FocusLockMetrics {
    static let holdDuration: TimeInterval = 1.2
}
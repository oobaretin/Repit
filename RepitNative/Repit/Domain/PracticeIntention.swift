import Foundation

/// Parity with Capacitor `practiceIntention.ts`.
enum PracticeIntention {
    static let maxLength = 48

    static func normalize(_ value: String) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxLength))
    }
}
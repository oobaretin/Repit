import Foundation

enum DisplayName {
    private static let maxLength = 32

    static func normalize(_ value: String) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxLength))
    }

    static func firstName(from name: String) -> String {
        let trimmed = normalize(name)
        guard !trimmed.isEmpty else { return "" }
        return trimmed.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
    }

    static func sessionCompleteGreeting(displayName: String) -> String {
        let first = firstName(from: displayName)
        return first.isEmpty ? "Well done" : "Well done, \(first)"
    }

    static func welcomeGreeting(displayName: String) -> String {
        let first = firstName(from: displayName)
        return first.isEmpty ? "Welcome back" : "Welcome back, \(first)"
    }
}
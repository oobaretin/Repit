import Foundation

enum PracticeDeepLink {
    static let widgetPracticeStart = URL(string: "repit://practice?start=1")!

    /// Parse `repit://practice?start=1` from widget or external links.
    /// `nil` if the URL is not a practice deep link; otherwise whether `start=1` was set.
    static func parse(_ url: URL) -> Bool? {
        guard url.scheme?.lowercased() == "repit" else { return nil }
        guard url.host?.lowercased() == "practice" else { return nil }
        let start = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first(where: { $0.name == "start" })?
            .value
        return start == "1"
    }
}
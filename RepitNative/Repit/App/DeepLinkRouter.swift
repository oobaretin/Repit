import Foundation
import Observation

@Observable
@MainActor
final class DeepLinkRouter {
    var pendingAutoStart = false

    func handle(url: URL) {
        guard let autoStart = PracticeDeepLink.parse(url), autoStart else { return }
        pendingAutoStart = true
    }
}
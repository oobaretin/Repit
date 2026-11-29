import SwiftData
import SwiftUI

@main
struct RepitApp: App {
    @State private var deepLinkRouter = DeepLinkRouter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(deepLinkRouter)
                .onOpenURL { deepLinkRouter.handle(url: $0) }
        }
        .modelContainer(RepitModelContainer.shared)
    }
}
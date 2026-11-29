import SwiftData

enum RepitModelContainer {
    static let shared: ModelContainer = {
        let schema = Schema([
            PracticeSettings.self,
            SessionRecord.self,
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
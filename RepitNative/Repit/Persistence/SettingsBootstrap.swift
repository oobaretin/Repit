import SwiftData

enum SettingsBootstrap {
    @MainActor
    static func ensureDefaults(modelContext: ModelContext) throws {
        let descriptor = FetchDescriptor<PracticeSettings>()
        let existing = try modelContext.fetch(descriptor)
        guard existing.isEmpty else { return }
        modelContext.insert(PracticeSettings())
        try modelContext.save()
    }
}
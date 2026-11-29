import Foundation
import SwiftData

enum SessionStore {
    @MainActor
    static func recordCompletion(
        snapshot: SessionFinishedSnapshot,
        settings: PracticeSettings,
        modelContext: ModelContext
    ) {
        let completedAt = Date()
        let record = SessionRecord(
            completedAt: completedAt,
            reps: snapshot.reps,
            intervalSeconds: snapshot.intervalSeconds,
            tickSoundRaw: snapshot.tickSound.rawValue,
            durationSec: snapshot.durationSec
        )
        modelContext.insert(record)

        settings.totalSessions += 1
        settings.totalReps += snapshot.reps
        settings.lastSessionAt = completedAt

        trimHistory(modelContext: modelContext)
        SettingsStore.save(modelContext)
    }

    @MainActor
    private static func trimHistory(modelContext: ModelContext) {
        var descriptor = FetchDescriptor<SessionRecord>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        descriptor.fetchLimit = PracticeStats.maxSessionHistory + 1

        guard let records = try? modelContext.fetch(descriptor), records.count > PracticeStats.maxSessionHistory else {
            return
        }
        for record in records.dropFirst(PracticeStats.maxSessionHistory) {
            modelContext.delete(record)
        }
    }
}
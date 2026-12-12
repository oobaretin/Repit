import Foundation
import SwiftData

@Model
final class SessionRecord {
    var id: UUID
    var completedAt: Date
    var reps: Int
    var intervalSeconds: Double
    var tickSoundRaw: String
    var durationSec: Int?

    init(
        id: UUID = UUID(),
        completedAt: Date = .now,
        reps: Int,
        intervalSeconds: Double,
        tickSoundRaw: String,
        durationSec: Int? = nil
    ) {
        self.id = id
        self.completedAt = completedAt
        self.reps = reps
        self.intervalSeconds = intervalSeconds
        self.tickSoundRaw = tickSoundRaw
        self.durationSec = durationSec
    }

    var tickSound: TickSound {
        TickSound.resolved(rawValue: tickSoundRaw)
    }
}
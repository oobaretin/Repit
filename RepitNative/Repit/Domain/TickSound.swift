import Foundation

/// Parity with Capacitor `SoundOption`.
enum TickSound: String, CaseIterable, Codable, Identifiable {
    case mala = "Mala"
    case gong = "Gong"
    case crystal = "Crystal"
    case bowl = "Bowl"
    case none = "None"

    var id: String { rawValue }

    var isAudible: Bool { self != .none }

    var hint: String {
        switch self {
        case .mala: return "Warm bead"
        case .gong: return "Deep strike"
        case .crystal: return "Glass tick"
        case .bowl: return "Singing bowl"
        case .none: return "Haptics only"
        }
    }
}
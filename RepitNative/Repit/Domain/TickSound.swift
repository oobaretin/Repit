import Foundation

enum TickSound: String, CaseIterable, Codable, Identifiable {
    case mala = "Mala"

    var id: String { rawValue }

    var hint: String { "Warm bead" }

    static func resolved(rawValue: String) -> TickSound { .mala }
}
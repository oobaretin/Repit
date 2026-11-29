import Foundation

enum RepPresets {
    static let values = [27, 54, 108, 1000]

    static func label(for reps: Int) -> String {
        reps >= 1000 ? "1k" : "\(reps)"
    }
}
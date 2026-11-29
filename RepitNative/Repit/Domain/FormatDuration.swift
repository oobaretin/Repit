import Foundation

enum FormatDuration {
    static func string(seconds: Double) -> String {
        if seconds < 60 { return "\(Int(seconds.rounded()))s" }
        let mins = Int(seconds) / 60
        let secs = Int(seconds.rounded()) % 60
        if mins >= 60 {
            let hrs = mins / 60
            let remMins = mins % 60
            return remMins > 0 ? "\(hrs)h \(remMins)m" : "\(hrs)h"
        }
        return secs > 0 ? "\(mins)m \(secs)s" : "\(mins)m"
    }
}
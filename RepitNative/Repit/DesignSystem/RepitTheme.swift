import SwiftUI

/// Single source for color, spacing, type, and motion tokens.
enum RepitTheme {
    enum Colors {
        static let background = Color(red: 6 / 255, green: 9 / 255, blue: 18 / 255)
        static let surface = Color(red: 31 / 255, green: 41 / 255, blue: 55 / 255, opacity: 0.35)
        static let accent = Color(red: 34 / 255, green: 211 / 255, blue: 238 / 255)
        static let accentMuted = Color(red: 34 / 255, green: 211 / 255, blue: 238 / 255, opacity: 0.85)
        static let textPrimary = Color.white
        static let textSecondary = Color(red: 156 / 255, green: 163 / 255, blue: 175 / 255)
        static let textTertiary = Color(red: 107 / 255, green: 114 / 255, blue: 128 / 255)
        static let destructive = Color(red: 251 / 255, green: 113 / 255, blue: 133 / 255)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let s: CGFloat = 12
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
        static let minTouchTarget: CGFloat = 44
    }

    enum Typography {
        /// Semantic styles for Dynamic Type (ios-polish).
        static let largeTitle = Font.largeTitle.weight(.semibold)
        static let title = Font.title2.weight(.semibold)
        static let body = Font.body
        static let caption = Font.caption.weight(.medium)
        static let labelMeta = Font.caption2.weight(.medium)
        static let roundedLargeTitle = Font.system(.largeTitle, design: .rounded).weight(.semibold)
    }

    enum Motion {
        /// Sub-400ms for Doherty threshold feedback.
        static let quick: Double = 0.28
        static let standard: Double = 0.45

        static var springSnappy: Animation {
            .spring(response: 0.35, dampingFraction: 0.82)
        }

        static var springBouncy: Animation {
            .spring(response: 0.5, dampingFraction: 0.72)
        }

        /// Smooth ring fill between Mala ticks (one interval).
        static var smoothInterval: Animation {
            .linear(duration: 0.05)
        }

        static func preferred(_ reduceMotion: Bool, _ animation: Animation) -> Animation? {
            reduceMotion ? nil : animation
        }
    }

    enum Accessibility {
        static let accentOnBackgroundContrastRatio = 4.5
    }
}
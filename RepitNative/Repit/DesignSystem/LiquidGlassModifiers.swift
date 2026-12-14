import SwiftUI

/// Liquid Glass–inspired surfaces (material + luminous edge). iOS 17+; enhances on newer OS materials.
enum RepitGlass {
    static let cornerRadius: CGFloat = 16
    static let circlePlateOpacity: Double = 0.12

    /// Nested radius: inner = outer − padding (ios-polish).
    static func insetCornerRadius(outer: CGFloat = cornerRadius, padding: CGFloat = RepitTheme.Spacing.s) -> CGFloat {
        max(4, outer - padding)
    }

    static var edgeGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.22),
                RepitTheme.Colors.accent.opacity(0.35),
                Color.white.opacity(0.08),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var glowGradient: RadialGradient {
        RadialGradient(
            colors: [
                RepitTheme.Colors.accent.opacity(0.55),
                RepitTheme.Colors.accent.opacity(0.12),
                Color.clear,
            ],
            center: .center,
            startRadius: 8,
            endRadius: 160
        )
    }
}

struct GlassCardBackground: View {
    var cornerRadius: CGFloat = RepitGlass.cornerRadius

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(RepitTheme.Colors.accent.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(RepitGlass.edgeGradient, lineWidth: 1)
            )
    }
}

/// Inset list row background for `Form` / `List` (Settings).
struct GlassFormRowBackground: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(RepitTheme.Colors.accent.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
    }
}

extension View {
    func repitGlassFormSurface() -> some View {
        listRowBackground(GlassFormRowBackground())
            .listRowSeparatorTint(Color.white.opacity(0.08))
    }

    func repitGlassCard(cornerRadius: CGFloat = RepitGlass.cornerRadius) -> some View {
        background {
            GlassCardBackground(cornerRadius: cornerRadius)
        }
    }

    /// Glass surface with stronger cyan edge when selected (paywall plans, etc.).
    func repitGlassSelectableCard(selected: Bool, cornerRadius: CGFloat = RepitGlass.cornerRadius) -> some View {
        background {
            GlassCardBackground(cornerRadius: cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(RepitTheme.Colors.accent.opacity(selected ? 0.14 : 0))
                )
        }
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    selected ? RepitTheme.Colors.accent.opacity(0.65) : Color.white.opacity(0.08),
                    lineWidth: selected ? 2 : 1
                )
        )
        .shadow(color: RepitTheme.Colors.accent.opacity(selected ? 0.25 : 0), radius: selected ? 12 : 0)
    }
}
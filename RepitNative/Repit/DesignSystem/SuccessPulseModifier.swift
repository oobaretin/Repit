import SwiftUI

/// Brief scale + opacity pulse for successful actions (paired with haptics at call site).
struct SuccessPulseModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var trigger: Bool

    @State private var scale: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: trigger) { _, active in
                guard active else { return }
                trigger = false
                guard !reduceMotion else { return }
                withAnimation(RepitTheme.Motion.springSnappy) {
                    scale = 1.04
                }
                withAnimation(RepitTheme.Motion.springSnappy.delay(0.12)) {
                    scale = 1
                }
            }
    }
}

extension View {
    func successPulse(trigger: Binding<Bool>) -> some View {
        modifier(SuccessPulseModifier(trigger: trigger))
    }
}
import SwiftUI

struct FocusLockOverlayView: View {
    var onUnlock: () -> Void

    @State private var holdProgress: CGFloat = 0
    @State private var holdTask: Task<Void, Never>?

    var body: some View {
        VStack {
            Spacer()
            holdButton
                .padding(.bottom, RepitTheme.Spacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .allowsHitTesting(true)
        .accessibilityElement(children: .contain)
    }

    private var holdButton: some View {
        VStack(spacing: RepitTheme.Spacing.s) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 3)
                    .frame(width: 48, height: 48)
                Circle()
                    .trim(from: 0, to: holdProgress)
                    .stroke(RepitTheme.Colors.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-90))
                Image(systemName: "lock.open.fill")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(RepitTheme.Colors.accent)
            }
            Text("Hold to exit practice mode")
                .font(RepitTheme.Typography.labelMeta)
                .foregroundStyle(RepitTheme.Colors.textSecondary)
        }
        .padding(.horizontal, RepitTheme.Spacing.xl)
        .padding(.vertical, RepitTheme.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.black.opacity(0.75))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.1)))
        )
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in beginHoldIfNeeded() }
                .onEnded { _ in cancelHold() }
        )
        .accessibilityLabel("Hold to exit practice mode")
        .accessibilityAddTraits(.isButton)
    }

    private func beginHoldIfNeeded() {
        guard holdTask == nil else { return }
        holdTask = Task { @MainActor in
            let start = Date()
            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(start)
                holdProgress = CGFloat(min(1, elapsed / FocusLockMetrics.holdDuration))
                if elapsed >= FocusLockMetrics.holdDuration {
                    guard holdTask != nil else { return }
                    holdTask?.cancel()
                    holdTask = nil
                    holdProgress = 0
                    HapticFeedback.success()
                    onUnlock()
                    return
                }
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
    }

    private func cancelHold() {
        holdTask?.cancel()
        holdTask = nil
        holdProgress = 0
    }
}
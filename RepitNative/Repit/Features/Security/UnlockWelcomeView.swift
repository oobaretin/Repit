import SwiftUI

struct UnlockWelcomeView: View {
    let displayName: String
    var onUnlock: () -> Void

    @State private var busy = false
    @State private var errorMessage = ""
    @State private var exiting = false

    private var biometricAvailable: Bool { AppLockService.biometricAvailable() }

    var body: some View {
        ZStack {
            RepitTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: RepitTheme.Spacing.l) {
                Spacer()

                OnboardingBrandMarkStatic()
                    .scaleEffect(exiting ? 1.04 : 1)
                    .animation(.easeOut(duration: 0.45), value: exiting)

                Text(DisplayName.welcomeGreeting(displayName: displayName))
                    .font(RepitTheme.Typography.title)
                    .foregroundStyle(RepitTheme.Colors.textPrimary)
                    .opacity(exiting ? 0 : 1)

                Spacer()

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(RepitTheme.Typography.caption)
                        .foregroundStyle(RepitTheme.Colors.destructive)
                }

                Button(action: handleUnlock) {
                    Label(unlockLabel, systemImage: "lock.open.fill")
                        .font(RepitTheme.Typography.body.weight(.semibold))
                        .foregroundStyle(Color(red: 3 / 255, green: 7 / 255, blue: 18 / 255))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, RepitTheme.Spacing.m)
                        .background(RoundedRectangle(cornerRadius: 16).fill(RepitTheme.Colors.accent))
                }
                .buttonStyle(.plain)
                .disabled(busy || exiting)
                .padding(.horizontal, RepitTheme.Spacing.l)
                .padding(.bottom, RepitTheme.Spacing.xl)
            }
        }
        .preferredColorScheme(.dark)
        .accessibilityElement(children: .contain)
    }

    private var unlockLabel: String {
        biometricAvailable ? "Unlock with Face ID" : "Tap to unlock"
    }

    private func handleUnlock() {
        guard !busy, !exiting else { return }
        busy = true
        errorMessage = ""

        Task {
            if biometricAvailable {
                let ok = await AppLockService.authenticate()
                busy = false
                if ok {
                    finishUnlock()
                } else {
                    errorMessage = "Could not verify identity"
                }
                return
            }
            busy = false
            finishUnlock()
        }
    }

    private func finishUnlock() {
        exiting = true
        HapticFeedback.light()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            onUnlock()
        }
    }
}

/// Shared brand ring from onboarding (extracted for unlock splash).
struct OnboardingBrandMarkStatic: View {
    var body: some View {
        BrandRingView(size: 128)
    }
}
import AuthenticationServices
import SwiftUI

struct LandingView: View {
    @Environment(AuthViewModel.self) private var auth

    @State private var googlePresenter: UIViewController?
    @State private var showEmailAuth = false

    var body: some View {
        ZStack {
            VaultBackground()

            VStack(spacing: 22) {
                Spacer(minLength: 12)

                VStack(alignment: .leading, spacing: 10) {
                    Text("The AI Architect Vault")
                        .font(.system(size: 34, weight: .bold, design: .default))
                        .foregroundStyle(VaultTheme.textPrimary)

                    Text("Elite prompts, debugger fixes, assets, and masterclasses—synced when you sign in.")
                        .font(VaultTheme.bodyFont)
                        .foregroundStyle(VaultTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)

                VStack(spacing: 12) {
                    SignInWithAppleButton(.signIn) { request in
                        Haptics.lightImpact()
                        auth.prepareAppleRequest(request)
                    } onCompletion: { result in
                        Task { await auth.handleAppleCompletion(result) }
                    }
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(VaultTheme.stroke, lineWidth: 1)
                    )

                    Button {
                        Haptics.lightImpact()
                        guard let presenter = googlePresenter else {
                            auth.reportIssue("Unable to present Google sign-in yet—try again in a moment.")
                            return
                        }
                        Task { await auth.signInWithGoogle(presenting: presenter) }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "g.circle.fill")
                                .font(.system(size: 20, weight: .semibold))
                            Text("Sign in with Google")
                                .font(.system(.headline, design: .default).weight(.semibold))
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(VaultTheme.textPrimary)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(VaultTheme.backgroundElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(VaultTheme.stroke, lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.lightImpact()
                        showEmailAuth = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "envelope.fill")
                            Text("Email / Password")
                                .font(.system(.headline, design: .default).weight(.semibold))
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(VaultTheme.neonBlue)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(VaultTheme.neonBlueSoft)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(VaultTheme.neonBlue.opacity(0.35), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)

                Spacer()

                Text("Cloud sync uses Firebase Auth + Firestore. Add your real `GoogleService-Info.plist` to enable sign-in.")
                    .font(.footnote)
                    .foregroundStyle(VaultTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 26)
                    .padding(.bottom, 18)
            }
        }
        .background(
            ViewControllerAnchor { vc in
                googlePresenter = vc
            }
            .frame(width: 0, height: 0)
        )
        .sheet(isPresented: $showEmailAuth) {
            EmailAuthSheet()
                .presentationDetents([.medium, .large])
        }
        .alert("Sign-in", isPresented: Binding(get: {
            auth.lastErrorMessage != nil
        }, set: { newValue in
            if !newValue { auth.consumeErrorMessage() }
        })) {
            Button("OK", role: .cancel) {
                auth.consumeErrorMessage()
            }
        } message: {
            Text(auth.lastErrorMessage ?? "")
        }
    }
}

private struct VaultBackground: View {
    var body: some View {
        ZStack {
            VaultTheme.backgroundDeep.ignoresSafeArea()

            RadialGradient(
                colors: [
                    VaultTheme.neonBlue.opacity(0.22),
                    Color.clear,
                ],
                center: .topLeading,
                startRadius: 10,
                endRadius: 520
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color.white.opacity(0.06),
                    Color.clear,
                ],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 520
            )
            .ignoresSafeArea()
        }
    }
}

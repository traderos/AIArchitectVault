import AuthenticationServices
import CryptoKit
import FirebaseAuth
import FirebaseCore
import Foundation
import GoogleSignIn
import Security
import UIKit

@MainActor
@Observable
final class AuthViewModel: NSObject {
    private(set) var firebaseUser: User?
    private(set) var userProfile: UserProfile?
    private(set) var lastErrorMessage: String?

    private var authHandle: AuthStateDidChangeListenerHandle?
    private var activeRawNonce: String?

    private let profileService = FirestoreProfileService()

    var isSignedIn: Bool { firebaseUser != nil }

    override init() {
        super.init()
        FirebaseBootstrap.configureIfNeeded()

        if FirebaseBootstrap.isConfigured {
            firebaseUser = Auth.auth().currentUser
            authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
                guard let self else { return }
                Task { @MainActor in
                    self.firebaseUser = user
                    self.lastErrorMessage = nil
                    if let user {
                        await self.refreshProfile(for: user)
                    } else {
                        self.userProfile = nil
                    }
                }
            }

            Task { await refreshProfileIfPossible() }
        } else {
            firebaseUser = nil
            userProfile = nil
        }
    }

    deinit {
        if let authHandle {
            Auth.auth().removeStateDidChangeListener(authHandle)
        }
    }

    func consumeErrorMessage() {
        lastErrorMessage = nil
    }

    func reportIssue(_ message: String) {
        lastErrorMessage = message
        Haptics.warning()
    }

    func signOut() throws {
        guard FirebaseBootstrap.isConfigured else {
            lastErrorMessage = "Firebase is not configured yet. Add your real `GoogleService-Info.plist`."
            return
        }
        try Auth.auth().signOut()
        userProfile = nil
        Haptics.success()
    }

    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = Self.randomNonceString()
        activeRawNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.sha256(nonce)
    }

    func handleAppleCompletion(_ result: Result<ASAuthorization, Error>) async {
        do {
            try await performAppleSignIn(result)
        } catch {
            lastErrorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func signInWithGoogle(presenting viewController: UIViewController) async {
        do {
            try await performGoogleSignIn(presenting: viewController)
        } catch {
            lastErrorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func signInWithEmail(email: String, password: String) async {
        do {
            try await performEmailSignIn(email: email, password: password)
        } catch {
            lastErrorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func createAccountWithEmail(email: String, password: String, displayName: String) async {
        do {
            guard FirebaseBootstrap.isConfigured else {
                throw NSError(domain: "VaultAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Firebase is not configured yet."])
            }

            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            if !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let change = result.user.createProfileChangeRequest()
                change.displayName = displayName
                try await change.commitChanges()
            }

            try await profileService.ensureUserProfile(displayName: defaultDisplayName(for: result.user, fallback: displayName))
            await refreshProfile(for: result.user)
            Haptics.success()
        } catch {
            lastErrorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    private func refreshProfileIfPossible() async {
        guard let user = Auth.auth().currentUser else { return }
        await refreshProfile(for: user)
    }

    private func refreshProfile(for user: User) async {
        guard FirebaseBootstrap.isConfigured else { return }

        do {
            if let cloud = try await profileService.fetchUserProfile() {
                userProfile = cloud
                return
            }
        } catch {
            // Fall through to Auth-derived profile.
        }

        let joined = user.metadata.creationDate ?? Date()
        let name = defaultDisplayName(for: user, fallback: "Architect")
        userProfile = UserProfile(displayName: name, joinedAt: joined)
    }

    private func performAppleSignIn(_ result: Result<ASAuthorization, Error>) async throws {
        guard FirebaseBootstrap.isConfigured else {
            throw NSError(domain: "VaultAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Firebase is not configured yet."])
        }

        switch result {
        case .failure(let error):
            throw error
        case .success(let authorization):
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                throw NSError(domain: "VaultAuth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid Apple credential."])
            }

            guard let tokenData = appleIDCredential.identityToken else {
                throw NSError(domain: "VaultAuth", code: 3, userInfo: [NSLocalizedDescriptionKey: "Missing Apple identity token."])
            }

            guard let idToken = String(data: tokenData, encoding: .utf8) else {
                throw NSError(domain: "VaultAuth", code: 4, userInfo: [NSLocalizedDescriptionKey: "Unable to decode Apple identity token."])
            }

            guard let rawNonce = activeRawNonce else {
                throw NSError(domain: "VaultAuth", code: 5, userInfo: [NSLocalizedDescriptionKey: "Missing Apple nonce. Try again."])
            }

            let credential = OAuthProvider.credential(withProviderID: "apple.com", idToken: idToken, rawNonce: rawNonce)
            let authResult = try await Auth.auth().signIn(with: credential)

            let appleName = [appleIDCredential.fullName?.givenName, appleIDCredential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            let fallbackName = appleName.isEmpty ? defaultDisplayName(for: authResult.user, fallback: "Architect") : appleName
            try await profileService.ensureUserProfile(displayName: fallbackName)
            await refreshProfile(for: authResult.user)
            activeRawNonce = nil
            Haptics.success()
        }
    }

    private func performGoogleSignIn(presenting viewController: UIViewController) async throws {
        guard FirebaseBootstrap.isConfigured else {
            throw NSError(domain: "VaultAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Firebase is not configured yet."])
        }

        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw NSError(domain: "VaultAuth", code: 6, userInfo: [NSLocalizedDescriptionKey: "Missing Firebase client ID."])
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        let signInResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: viewController)
        let user = signInResult.user

        guard let idToken = user.idToken?.tokenString else {
            throw NSError(domain: "VaultAuth", code: 7, userInfo: [NSLocalizedDescriptionKey: "Missing Google ID token."])
        }

        let accessToken = user.accessToken.tokenString
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        let authResult = try await Auth.auth().signIn(with: credential)

        let googleName = user.profile?.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let fallbackName = googleName.isEmpty ? defaultDisplayName(for: authResult.user, fallback: "Architect") : googleName
        try await profileService.ensureUserProfile(displayName: fallbackName)
        await refreshProfile(for: authResult.user)
        Haptics.success()
    }

    private func performEmailSignIn(email: String, password: String) async throws {
        guard FirebaseBootstrap.isConfigured else {
            throw NSError(domain: "VaultAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Firebase is not configured yet."])
        }

        let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
        try await profileService.ensureUserProfile(displayName: defaultDisplayName(for: authResult.user, fallback: "Architect"))
        await refreshProfile(for: authResult.user)
        Haptics.success()
    }

    private func defaultDisplayName(for user: User, fallback: String) -> String {
        if let name = user.displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            return name
        }

        if let email = user.email, let local = email.split(separator: "@").first {
            return String(local)
        }

        let trimmed = fallback.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Architect" : trimmed
    }

    private static func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    // Adapted from Firebase docs: secure random nonce for Sign in with Apple.
    private static func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length

        while remainingLength > 0 {
            let randoms: [UInt8] = (0 ..< 16).map { _ in
                var random: UInt8 = 0
                let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
                if errorCode != errSecSuccess {
                    return UInt8.random(in: .min ... .max)
                }
                return random
            }

            randoms.forEach { random in
                if remainingLength == 0 {
                    return
                }

                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }

        return result
    }
}

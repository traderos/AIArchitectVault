import SwiftUI

struct RootView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(VaultRepository.self) private var vault

    var body: some View {
        Group {
            if auth.isSignedIn {
                MainTabView()
            } else {
                LandingView()
            }
        }
        .preferredColorScheme(.dark)
        .tint(VaultTheme.neonBlue)
        .onAppear {
            if auth.isSignedIn {
                vault.startCloudSyncIfPossible()
            }
        }
        .onChange(of: auth.isSignedIn) { _, signedIn in
            if signedIn {
                vault.startCloudSyncIfPossible()
            } else {
                vault.stopCloudSync()
            }
        }
    }
}

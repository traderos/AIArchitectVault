import SwiftUI

@main
struct TheAIArchitectVaultApp: App {
    @State private var authViewModel = AuthViewModel()
    @State private var vaultRepository = VaultRepository()
    @State private var bookmarkStore = BookmarkStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(authViewModel)
                .environment(vaultRepository)
                .environment(bookmarkStore)
        }
    }
}

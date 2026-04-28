import SwiftUI

@main
struct VibeLaunchApp: App {
    @StateObject private var store = AppStateStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(.dark)
                .environmentObject(store)
        }
    }
}

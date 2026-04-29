import SwiftUI

@main
struct VibeLaunchApp: App {
    @StateObject private var store = AppStateStore()

    init() {
        // Force dark appearance on UIKit components
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithOpaqueBackground()
        navBarAppearance.backgroundColor = UIColor(red: 0.07, green: 0.07, blue: 0.10, alpha: 1)
        navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
        UINavigationBar.appearance().compactAppearance = navBarAppearance

        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1)
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance

        let tableAppearance = UITableView.appearance()
        tableAppearance.backgroundColor = UIColor(red: 0.07, green: 0.07, blue: 0.10, alpha: 1)
        tableAppearance.separatorColor = UIColor.white.withAlphaComponent(0.08)
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(.dark)
                .environmentObject(store)
        }
    }
}

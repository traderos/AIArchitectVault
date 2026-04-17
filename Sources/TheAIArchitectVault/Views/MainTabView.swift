import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    enum Tab: Hashable {
        case home
        case vault
        case bookmarks
        case account
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(Tab.home)

            NavigationStack {
                VaultResourcesListView()
            }
            .tabItem {
                Label("Vault", systemImage: "archivebox.fill")
            }
            .tag(Tab.vault)

            NavigationStack {
                BookmarksView()
            }
            .tabItem {
                Label("Bookmarks", systemImage: "bookmark.fill")
            }
            .tag(Tab.bookmarks)

            NavigationStack {
                AccountView()
            }
            .tabItem {
                Label("Account", systemImage: "person.crop.circle")
            }
            .tag(Tab.account)
        }
        .tint(VaultTheme.neonBlue)
    }
}

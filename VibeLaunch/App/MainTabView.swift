import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            AuditTab()
                .tabItem {
                    Label("Audit", systemImage: "checkmark.shield.fill")
                }
                .tag(0)

            StudioTab()
                .tabItem {
                    Label("Studio", systemImage: "photo.fill")
                }
                .tag(1)

            PromptVaultTab()
                .tabItem {
                    Label("Prompts", systemImage: "doc.text.fill")
                }
                .tag(2)

            CloudSyncTab()
                .tabItem {
                    Label("Cloud Sync", systemImage: "cloud.fill")
                }
                .tag(3)
        }
        .tint(Theme.neonBlue)
    }
}

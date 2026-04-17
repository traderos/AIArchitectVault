import SwiftUI

struct HomeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Dashboard")
                        .font(.system(size: 28, weight: .bold, design: .default))
                        .foregroundStyle(VaultTheme.textPrimary)

                    Text("Bento modules tuned for shipping AI-native iOS apps.")
                        .font(VaultTheme.bodyFont)
                        .foregroundStyle(VaultTheme.textSecondary)
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)

                DashboardView()
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
            }
        }
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: VaultCategory.self) { category in
            CategoryResourcesView(category: category)
        }
        .navigationDestination(for: VaultResource.self) { resource in
            ResourceDetailView(resource: resource)
        }
    }
}

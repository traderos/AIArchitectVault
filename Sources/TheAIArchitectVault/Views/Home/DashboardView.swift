import SwiftUI

struct DashboardView: View {
    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(VaultCategory.allCases) { category in
                NavigationLink(value: category) {
                    BentoCard(category: category)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

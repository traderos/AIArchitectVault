import SwiftUI

struct VaultResourcesListView: View {
    @Environment(VaultRepository.self) private var vault
    @State private var query = ""

    private var base: [VaultResource] {
        vault.mergedResources
    }

    private var filtered: [VaultResource] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return base }

        return base.filter { resource in
            if resource.title.localizedCaseInsensitiveContains(q) { return true }
            if resource.summary.localizedCaseInsensitiveContains(q) { return true }
            if resource.content.localizedCaseInsensitiveContains(q) { return true }
            if resource.tags.contains(where: { $0.localizedCaseInsensitiveContains(q) }) { return true }
            return false
        }
    }

    var body: some View {
        List {
            Section {
                ForEach(filtered) { resource in
                    HStack(alignment: .top, spacing: 12) {
                        NavigationLink(value: resource) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 8) {
                                    Image(systemName: resource.category.symbolName)
                                        .foregroundStyle(VaultTheme.neonBlue)

                                    Text(resource.title)
                                        .font(.system(.headline, design: .default).weight(.semibold))
                                        .foregroundStyle(VaultTheme.textPrimary)
                                }

                                Text(resource.summary)
                                    .font(.footnote)
                                    .foregroundStyle(VaultTheme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.vertical, 6)
                        }

                        ResourceRowAccessory(resource: resource)
                    }
                    .listRowBackground(VaultTheme.backgroundElevated)
                }
            } header: {
                Text("Resources")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(VaultTheme.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationTitle("Vault")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, prompt: "Search resources")
        .navigationDestination(for: VaultResource.self) { resource in
            ResourceDetailView(resource: resource)
        }
    }
}

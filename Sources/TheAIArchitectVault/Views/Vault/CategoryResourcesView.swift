import SwiftUI

struct CategoryResourcesView: View {
    let category: VaultCategory

    @Environment(VaultRepository.self) private var vault
    @State private var query = ""

    private var base: [VaultResource] {
        vault.resources(in: category)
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
                                Text(resource.title)
                                    .font(.system(.headline, design: .default).weight(.semibold))
                                    .foregroundStyle(VaultTheme.textPrimary)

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
                Text(category.displayName.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(VaultTheme.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationTitle(category.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Search \(category.displayName)")
    }
}

import SwiftUI

struct BookmarksView: View {
    @Environment(VaultRepository.self) private var vault
    @Environment(BookmarkStore.self) private var bookmarks
    @State private var query = ""

    private var base: [VaultResource] {
        let ids = bookmarks.bookmarkedIDs
        return vault.mergedResources.filter { ids.contains($0.id) }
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
        Group {
            if base.isEmpty {
                ContentUnavailableView(
                    "No bookmarks yet",
                    systemImage: "bookmark",
                    description: Text("Bookmark items from the detail screen or list accessories.")
                )
                .foregroundStyle(VaultTheme.textSecondary)
            } else {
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
                    }
                }
                .scrollContentBackground(.hidden)
                .background(VaultTheme.backgroundDeep.ignoresSafeArea())
                .searchable(text: $query, prompt: "Search bookmarks")
            }
        }
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: VaultResource.self) { resource in
            ResourceDetailView(resource: resource)
        }
    }
}

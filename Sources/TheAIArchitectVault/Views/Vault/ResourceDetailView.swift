import SwiftUI

struct ResourceDetailView: View {
    let resource: VaultResource

    @Environment(BookmarkStore.self) private var bookmarks
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        Image(systemName: resource.category.symbolName)
                            .foregroundStyle(VaultTheme.neonBlue)

                        Text(resource.category.displayName.uppercased())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(VaultTheme.textSecondary)

                        Spacer(minLength: 0)
                    }

                    Text(resource.title)
                        .font(.system(size: 28, weight: .bold, design: .default))
                        .foregroundStyle(VaultTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(resource.summary)
                        .font(VaultTheme.bodyFont)
                        .foregroundStyle(VaultTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let embed = resource.videoEmbedURL, resource.category == .videoMasterclass {
                    WebVideoPlayer(url: embed)
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(VaultTheme.stroke, lineWidth: 1)
                        )
                }

                if let link = resource.linkURL {
                    Link(destination: link) {
                        HStack(spacing: 10) {
                            Image(systemName: "link")
                            Text("Open reference link")
                                .font(.system(.headline, design: .default).weight(.semibold))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .foregroundStyle(VaultTheme.textPrimary)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(VaultTheme.backgroundElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(VaultTheme.stroke, lineWidth: 1)
                                )
                        )
                    }
                    .simultaneousGesture(TapGesture().onEnded {
                        Haptics.lightImpact()
                    })
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Vault Content")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(VaultTheme.textSecondary)

                    Text(resource.content)
                        .font(VaultTheme.monoFont)
                        .foregroundStyle(VaultTheme.textPrimary)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.black.opacity(0.35))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(VaultTheme.stroke, lineWidth: 1)
                                )
                        )
                        .textSelection(.enabled)
                }

                if !resource.tags.isEmpty {
                    FlowTags(tags: resource.tags)
                }
            }
            .padding(18)
            .padding(.bottom, 18)
        }
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    Haptics.lightImpact()
                    Clipboard.copy(resource.content)
                } label: {
                    Image(systemName: "doc.on.doc")
                }

                Button {
                    Haptics.lightImpact()
                    showShare = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }

                Button {
                    Haptics.mediumImpact()
                    bookmarks.toggle(id: resource.id)
                } label: {
                    Image(systemName: bookmarks.isBookmarked(id: resource.id) ? "bookmark.fill" : "bookmark")
                }
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
                .presentationDetents([.medium, .large])
        }
    }

    private var shareItems: [Any] {
        var items: [Any] = [
            "\(resource.title)\n\n\(resource.content)",
        ]

        if let url = resource.linkURL {
            items.append(url)
        }

        return items
    }
}

private struct FlowTags: View {
    let tags: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tags")
                .font(.caption.weight(.semibold))
                .foregroundStyle(VaultTheme.textSecondary)

            FlexibleTagWrap(tags: tags)
        }
    }
}

/// Lightweight wrapping tag layout without external layout dependencies.
private struct FlexibleTagWrap: View {
    let tags: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { tag in
                        Text(tag)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(VaultTheme.textPrimary)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(VaultTheme.backgroundElevated)
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .stroke(VaultTheme.stroke, lineWidth: 1)
                                    )
                            )
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var rows: [[String]] {
        // Simple row packing based on character count (good enough for small tag sets).
        var result: [[String]] = []
        var current: [String] = []
        var currentWeight = 0

        for tag in tags {
            let weight = tag.count + 6
            if currentWeight + weight > 46, !current.isEmpty {
                result.append(current)
                current = []
                currentWeight = 0
            }
            current.append(tag)
            currentWeight += weight
        }

        if !current.isEmpty {
            result.append(current)
        }

        return result
    }
}

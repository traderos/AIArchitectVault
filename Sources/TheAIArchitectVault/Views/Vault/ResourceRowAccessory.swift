import SwiftUI

struct ResourceRowAccessory: View {
    let resource: VaultResource

    @Environment(BookmarkStore.self) private var bookmarks
    @State private var showShare = false

    var body: some View {
        VStack(spacing: 10) {
            Button {
                Haptics.lightImpact()
                Clipboard.copy(resource.content)
            } label: {
                Image(systemName: "doc.on.doc")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(VaultTheme.neonBlue)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(VaultTheme.neonBlueSoft)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Copy to clipboard")

            Button {
                Haptics.lightImpact()
                showShare = true
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(VaultTheme.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(VaultTheme.backgroundDeep.opacity(0.9))
                            .overlay(Circle().stroke(VaultTheme.stroke, lineWidth: 1))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Share")

            Button {
                Haptics.mediumImpact()
                bookmarks.toggle(id: resource.id)
            } label: {
                Image(systemName: bookmarks.isBookmarked(id: resource.id) ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(VaultTheme.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(VaultTheme.backgroundDeep.opacity(0.9))
                            .overlay(Circle().stroke(VaultTheme.stroke, lineWidth: 1))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle bookmark")
        }
        .padding(.top, 2)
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

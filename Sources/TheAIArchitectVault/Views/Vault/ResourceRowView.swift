import SwiftUI

struct ResourceRowView: View {
    let resource: VaultResource
    var onOpen: () -> Void

    @State private var showShare = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    Haptics.lightImpact()
                    onOpen()
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(resource.title)
                            .font(.system(.headline, design: .default).weight(.semibold))
                            .foregroundStyle(VaultTheme.textPrimary)
                            .multilineTextAlignment(.leading)

                        Text(resource.summary)
                            .font(.footnote)
                            .foregroundStyle(VaultTheme.textSecondary)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                VStack(spacing: 10) {
                    Button {
                        Haptics.mediumImpact()
                        Clipboard.copy(resource.content)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(VaultTheme.neonBlue)
                            .frame(width: 34, height: 34)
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
                            .frame(width: 34, height: 34)
                            .background(
                                Circle().fill(Color.white.opacity(0.06))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Share")
                }
            }
        }
        .padding(.vertical, 6)
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [resource.shareText])
        }
    }
}

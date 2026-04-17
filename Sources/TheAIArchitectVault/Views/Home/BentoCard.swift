import SwiftUI

struct BentoCard: View {
    let category: VaultCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: category.symbolName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(VaultTheme.neonBlue)

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(VaultTheme.textSecondary)
            }

            Text(category.displayName)
                .font(.system(.headline, design: .default).weight(.semibold))
                .foregroundStyle(VaultTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(VaultTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .vaultCardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            VaultTheme.neonBlue.opacity(0.55),
                            Color.white.opacity(0.06),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    private var subtitle: String {
        switch category {
        case .promptLibrary:
            "Copy-paste prompts with instant filters."
        case .debugger:
            "Xcode + TestFlight errors, distilled fixes."
        case .assetStash:
            "Design links and iconography starters."
        case .videoMasterclass:
            "Embedded YouTube / Vimeo lessons."
        }
    }
}

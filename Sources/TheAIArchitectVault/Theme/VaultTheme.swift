import SwiftUI

enum VaultTheme {
    static let backgroundDeep = Color(red: 0.07, green: 0.08, blue: 0.10)
    static let backgroundElevated = Color(red: 0.11, green: 0.12, blue: 0.15)
    static let stroke = Color.white.opacity(0.08)
    static let neonBlue = Color(red: 0.20, green: 0.72, blue: 1.00)
    static let neonBlueSoft = Color(red: 0.20, green: 0.72, blue: 1.00).opacity(0.18)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let danger = Color(red: 1.0, green: 0.35, blue: 0.45)

    static let titleFont = Font.system(.title3, design: .default).weight(.semibold)
    static let headlineFont = Font.system(.headline, design: .default).weight(.semibold)
    static let bodyFont = Font.system(.body, design: .default)
    static let monoFont = Font.system(.body, design: .monospaced)
}

struct NeonOutlineCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(VaultTheme.backgroundElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(VaultTheme.stroke, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func vaultCardStyle() -> some View {
        modifier(NeonOutlineCard())
    }
}

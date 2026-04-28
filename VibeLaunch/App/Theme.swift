import SwiftUI

enum Theme {
    static let neonBlue = Color(red: 0.0, green: 0.68, blue: 1.0)
    static let neonPurple = Color(red: 0.55, green: 0.35, blue: 1.0)
    static let cardBg = Color.white.opacity(0.06)
    static let cardBorder = Color.white.opacity(0.08)
    static let surfaceBg = Color(red: 0.07, green: 0.07, blue: 0.10)
    static let subtitleGray = Color.white.opacity(0.55)
    static let successGreen = Color(red: 0.2, green: 0.85, blue: 0.5)
    static let warningOrange = Color(red: 1.0, green: 0.6, blue: 0.2)

    static var neonGradient: LinearGradient {
        LinearGradient(colors: [neonBlue, neonPurple], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

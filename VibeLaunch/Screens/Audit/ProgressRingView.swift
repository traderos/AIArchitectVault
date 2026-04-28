import SwiftUI

struct ProgressRingView: View {
    let progress: Double
    let completedCount: Int
    let totalCount: Int

    private let ringSize: CGFloat = 140
    private let lineWidth: CGFloat = 12

    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)

            // Fill
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Theme.neonGradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: progress)

            // Center label
            centerLabel
        }
        .frame(width: ringSize, height: ringSize)
    }

    @ViewBuilder
    private var centerLabel: some View {
        VStack(spacing: 2) {
            if totalCount == 0 {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(Theme.neonBlue)
            } else {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("\(completedCount)/\(totalCount)")
                    .font(.caption)
                    .foregroundStyle(Theme.subtitleGray)
            }
        }
    }
}

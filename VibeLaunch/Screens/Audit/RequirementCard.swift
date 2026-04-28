import SwiftUI

struct RequirementCard: View {
    let featureName: String
    @Binding var requirement: Requirement

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            completionButton
            cardContent
        }
        .padding(16)
        .background(cardBackground)
        .animation(.easeInOut(duration: 0.25), value: requirement.isCompleted)
    }

    @ViewBuilder
    private var completionButton: some View {
        Button {
            requirement.isCompleted.toggle()
        } label: {
            Image(systemName: requirement.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(requirement.isCompleted ? Theme.successGreen : Theme.subtitleGray)
        }
        .buttonStyle(.plain)
        .padding(.top, 2)
    }

    @ViewBuilder
    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: requirement.icon)
                    .font(.caption)
                    .foregroundStyle(Theme.neonBlue)
                Text(requirement.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .strikethrough(requirement.isCompleted, color: Theme.subtitleGray)
            }
            Text(requirement.detail)
                .font(.caption)
                .foregroundStyle(Theme.subtitleGray)
                .fixedSize(horizontal: false, vertical: true)
            featureBadge
        }
    }

    @ViewBuilder
    private var featureBadge: some View {
        Text(featureName)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Theme.neonBlue)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Theme.neonBlue.opacity(0.15), in: Capsule())
    }

    @ViewBuilder
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Theme.cardBg)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.cardBorder, lineWidth: 1))
    }
}

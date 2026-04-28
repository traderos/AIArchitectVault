import SwiftUI

struct FeatureToggleRow: View {
    @Binding var feature: AppFeature

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: feature.icon)
                .font(.title3)
                .foregroundStyle(feature.isEnabled ? Theme.neonBlue : Theme.subtitleGray)
                .frame(width: 28)

            Text(feature.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)

            Spacer()

            Toggle("", isOn: $feature.isEnabled)
                .labelsHidden()
                .tint(Theme.neonBlue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Theme.cardBg, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.cardBorder, lineWidth: 1))
        .animation(.easeInOut(duration: 0.25), value: feature.isEnabled)
    }
}

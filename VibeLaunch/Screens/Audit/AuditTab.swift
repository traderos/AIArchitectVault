import SwiftUI
import UIKit

struct AuditTab: View {
    @EnvironmentObject private var store: AppStateStore

    private var activeRequirements: [(feature: String, req: Requirement, featureIdx: Int, reqIdx: Int)] {
        var result: [(String, Requirement, Int, Int)] = []
        for (fi, feature) in features.enumerated() where feature.isEnabled {
            for (ri, req) in feature.requirements.enumerated() {
                result.append((feature.name, req, fi, ri))
            }
        }
        return result
    }

    private var completedCount: Int { activeRequirements.filter(\.req.isCompleted).count }
    private var totalCount: Int { activeRequirements.count }
    private var progress: Double { totalCount == 0 ? 0 : Double(completedCount) / Double(totalCount) }
    private var features: [AppFeature] { store.features }
    private var blockers: [String] {
        activeRequirements
            .filter { !$0.req.isCompleted }
            .map { "\($0.feature): \($0.req.title)" }
    }
    private var submissionReady: Bool {
        totalCount > 0 && blockers.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    submissionGateSection
                    featureTogglesSection
                    requiredActionsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Theme.surfaceBg.ignoresSafeArea())
            .navigationTitle("The Audit")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset") {
                        store.resetAudit()
                    }
                    .foregroundStyle(Theme.neonBlue)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Copy Report") {
                        UIPasteboard.general.string = reportText()
                    }
                    .foregroundStyle(Theme.neonBlue)
                }
            }
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: 16) {
            ProgressRingView(progress: progress, completedCount: completedCount, totalCount: totalCount)
            statusLabel
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private var statusLabel: some View {
        let label = totalCount == 0 ? "Toggle features to begin your audit" :
                    completedCount == totalCount ? "All requirements met! 🎉" :
                    "\(totalCount - completedCount) action\(totalCount - completedCount == 1 ? "" : "s") remaining"
        Text(label)
            .font(.subheadline)
            .foregroundStyle(totalCount == completedCount && totalCount > 0 ? Theme.successGreen : Theme.subtitleGray)
    }

    @ViewBuilder
    private var featureTogglesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "App Features", icon: "slider.horizontal.3")
            Button {
                setAllFeaturesEnabled(true)
            } label: {
                Label("Enable All Compliance Checks", systemImage: "checkmark.circle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.neonBlue)
            }
            ForEach(features.indices, id: \.self) { idx in
                FeatureToggleRow(feature: binding(for: idx))
            }
        }
    }

    @ViewBuilder
    private var requiredActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Required Actions", icon: "exclamationmark.circle.fill")

            if activeRequirements.isEmpty {
                emptyStateCard
            } else {
                ForEach(activeRequirements, id: \.req.id) { item in
                    RequirementCard(
                        featureName: item.feature,
                        requirement: requirementBinding(featureIdx: item.featureIdx, reqIdx: item.reqIdx)
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var emptyStateCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.neonGradient)
            Text("No features enabled yet")
                .font(.headline).foregroundStyle(.white)
            Text("Toggle app features above to see Apple's requirements.")
                .font(.caption)
                .foregroundStyle(Theme.subtitleGray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Theme.cardBg, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.cardBorder, lineWidth: 1))
    }

    @ViewBuilder
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(Theme.neonBlue)
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private var submissionGateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Submission Gate", icon: "flag.checkered.2.crossed")
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: submissionReady ? "checkmark.seal.fill" : "xmark.seal.fill")
                        .foregroundStyle(submissionReady ? Theme.successGreen : .red)
                    Text(submissionReady ? "Ready for App Review submission" : "Not ready for submission")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }

                if blockers.isEmpty {
                    Text("All enabled App Store compliance rules in this audit are complete.")
                        .font(.caption)
                        .foregroundStyle(Theme.subtitleGray)
                } else {
                    Text("Open blockers (\(blockers.count)):")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                    ForEach(Array(blockers.prefix(4)), id: \.self) { blocker in
                        Text("• \(blocker)")
                            .font(.caption)
                            .foregroundStyle(Theme.subtitleGray)
                    }
                    if blockers.count > 4 {
                        Text("• +\(blockers.count - 4) more blockers")
                            .font(.caption)
                            .foregroundStyle(Theme.subtitleGray)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Theme.cardBg, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.cardBorder, lineWidth: 1))
        }
    }

    private func binding(for featureIdx: Int) -> Binding<AppFeature> {
        Binding(
            get: { store.features[featureIdx] },
            set: { store.features[featureIdx] = $0 }
        )
    }

    private func requirementBinding(featureIdx: Int, reqIdx: Int) -> Binding<Requirement> {
        Binding(
            get: { store.features[featureIdx].requirements[reqIdx] },
            set: { store.features[featureIdx].requirements[reqIdx] = $0 }
        )
    }

    private func setAllFeaturesEnabled(_ enabled: Bool) {
        for idx in store.features.indices {
            store.features[idx].isEnabled = enabled
        }
    }

    private func reportText() -> String {
        var lines: [String] = []
        lines.append("VibeLaunch Compliance Report")
        lines.append(submissionReady ? "Status: READY FOR SUBMISSION" : "Status: BLOCKED")
        lines.append("Completed: \(completedCount)/\(totalCount)")
        lines.append("")
        if blockers.isEmpty {
            lines.append("No open blockers.")
        } else {
            lines.append("Open blockers:")
            blockers.forEach { lines.append("- \($0)") }
        }
        return lines.joined(separator: "\n")
    }
}

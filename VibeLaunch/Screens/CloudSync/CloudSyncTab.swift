import SwiftUI
import UIKit

struct CloudSyncTab: View {
    @EnvironmentObject private var store: AppStateStore
    @State private var isRefreshing = false
    @State private var copiedPrompt: String?

    private let cloudSyncPrompts: [(title: String, body: String)] = [
        (
            "Setup iCloud Container",
            "Write the SwiftUI code to enable iCloud sync using SwiftData so my app's objects automatically sync across all the user's Apple devices."
        ),
        (
            "Initialize Firebase",
            "Provide the AppDelegate or App struct code to initialize Firebase in my project using the GoogleService-Info.plist file."
        ),
        (
            "Sync User Profile",
            "Write a script to save a user's name, bio, and profile picture URL to a cloud database and fetch it automatically on login."
        ),
        (
            "Real-Time Data Feed",
            "Create a 'Listener' function that updates my app's UI in real-time whenever a new entry is added to the cloud database."
        ),
        (
            "Offline-First Sync",
            "Configure my cloud logic so the app saves data locally when there is no internet and syncs it to the cloud the moment the connection returns."
        ),
        (
            "Secure User Data",
            "Write the 'Security Rules' for my database to ensure that users can only read and write their own data and nobody else's."
        ),
        (
            "Cloud Image Upload",
            "Build a function that takes a photo from the user's gallery, uploads it to cloud storage, and returns a shareable URL."
        ),
        (
            "Link Guest to Account",
            "Write the logic to allow a user to start using the app as a 'Guest' and later 'Upgrade' to a cloud-synced account without losing their data."
        ),
        (
            "Fetch Shared Data",
            "Create a query to pull public data that all users can see (like a community leaderboard or a public feed) from the cloud."
        ),
        (
            "Automated Cloud Backup",
            "Generate a prompt to set up a 'Weekly Backup' of all user-generated content to a secure cloud folder."
        )
    ]

    private let formatter: RelativeDateTimeFormatter = {
        let value = RelativeDateTimeFormatter()
        value.unitsStyle = .full
        return value
    }()

    var body: some View {
        NavigationStack {
            List {
                Section("App Store Connect API") {
                    TextField("Issuer ID", text: $store.issuerId)
                        .textInputAutocapitalization(.never)
                    TextField("Key ID", text: $store.keyId)
                        .textInputAutocapitalization(.never)
                    SecureField("Private key (.p8 PEM)", text: $store.privateKeySnippet)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)

                    HStack {
                        Button("Save Key Securely") {
                            store.saveCloudCredentials()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.neonBlue)

                        Spacer()

                        Button("Remove Saved Key") {
                            store.removeSavedCloudCredentials()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                    }

                    Text(store.hasStoredPrivateKey
                         ? "Private key is stored in iOS Keychain."
                         : "Private key is not currently stored.")
                        .font(.caption)
                        .foregroundStyle(Theme.subtitleGray)

                    Text("Security note: App Store Connect private keys are never sent anywhere except Apple’s API and are stored locally in Keychain.")
                        .font(.caption2)
                        .foregroundStyle(Theme.subtitleGray)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .listRowBackground(Theme.cardBg)

                Section("Build Monitor") {
                    Button {
                        Task { await refresh() }
                    } label: {
                        Label(isRefreshing ? "Syncing..." : "Sync from App Store Connect", systemImage: "arrow.clockwise")
                            .foregroundStyle(Theme.neonBlue)
                    }
                    .disabled(isRefreshing)

                    if let error = store.cloudSyncError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    ForEach(store.builds) { build in
                        buildRow(build)
                    }
                }
                .listRowBackground(Theme.cardBg)

                Section("Cloud Setup Guide") {
                    guideRow(
                        title: "The ID",
                        body: "You need an App Bundle ID (example: com.yourname.appname)."
                    )
                    guideRow(
                        title: "The Key",
                        body: "Download a secret file from Apple or Firebase."
                    )
                    guideRow(
                        title: "The Link",
                        body: "Drag that file into your AI tool (Cursor/Superapp) and say: 'Use this file to connect my app to the cloud.'"
                    )
                }
                .listRowBackground(Theme.cardBg)

                Section("Cloud Sync Prompt List") {
                    ForEach(cloudSyncPrompts, id: \.title) { prompt in
                        promptRow(title: prompt.title, body: prompt.body)
                    }
                }
                .listRowBackground(Theme.cardBg)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.surfaceBg.ignoresSafeArea())
            .navigationTitle("Cloud Sync")
            .navigationBarTitleDisplayMode(.large)
            .task {
                guard store.builds.isEmpty else { return }
                await refresh()
            }
        }
    }

    @ViewBuilder
    private func buildRow(_ build: BuildRecord) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("v\(build.version) (\(build.buildNumber))")
                    .foregroundStyle(.white)
                Text(formatter.localizedString(for: build.uploadedAt, relativeTo: .now))
                    .font(.caption)
                    .foregroundStyle(Theme.subtitleGray)
            }
            Spacer()
            Label(build.status.rawValue, systemImage: build.status.symbol)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color(for: build.status))
        }
        .padding(.vertical, 4)
    }

    private func color(for status: BuildStatus) -> Color {
        switch status {
        case .processing: return Theme.warningOrange
        case .readyToTest: return Theme.successGreen
        case .rejected: return .red
        }
    }

    private func refresh() async {
        isRefreshing = true
        await store.refreshBuilds()
        isRefreshing = false
    }

    @ViewBuilder
    private func guideRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Text(body)
                .font(.caption)
                .foregroundStyle(Theme.subtitleGray)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func promptRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Text(body)
                .font(.caption)
                .foregroundStyle(Theme.subtitleGray)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button(copiedPrompt == title ? "Copied" : "Copy Prompt") {
                    UIPasteboard.general.string = body
                    copiedPrompt = title
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(copiedPrompt == title ? Theme.successGreen : Theme.neonBlue)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    CloudSyncTab()
        .environmentObject(AppStateStore())
        .preferredColorScheme(.dark)
}

#Preview("Prompt Vault") {
    PromptVaultTab()
        .environmentObject(AppStateStore())
        .preferredColorScheme(.dark)
}

#Preview("Studio") {
    StudioTab()
        .environmentObject(AppStateStore())
        .preferredColorScheme(.dark)
}

#Preview("Audit") {
    AuditTab()
        .environmentObject(AppStateStore())
        .preferredColorScheme(.dark)
}

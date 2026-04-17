import SwiftUI

struct AccountView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(VaultRepository.self) private var vault

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(auth.userProfile?.displayName ?? "Architect")
                        .font(.system(.title2, design: .default).weight(.bold))
                        .foregroundStyle(VaultTheme.textPrimary)

                    if let joined = auth.userProfile?.joinedAt {
                        Text("Joined \(joined.formatted(date: .abbreviated, time: .omitted))")
                            .font(.footnote)
                            .foregroundStyle(VaultTheme.textSecondary)
                    }

                    Text(auth.firebaseUser?.email ?? auth.firebaseUser?.uid ?? "")
                        .font(.footnote)
                        .foregroundStyle(VaultTheme.textSecondary)
                        .textSelection(.enabled)
                }
                .padding(.vertical, 6)
                .listRowBackground(VaultTheme.backgroundElevated)
            } header: {
                Text("Profile")
            }

            Section {
                LabeledContent("Cloud sync") {
                    Text(vault.lastCloudSyncDate == nil ? "Local" : "Live")
                        .foregroundStyle(VaultTheme.neonBlue)
                        .font(.footnote.weight(.semibold))
                }
                .listRowBackground(VaultTheme.backgroundElevated)

                if let date = vault.lastCloudSyncDate {
                    LabeledContent("Last merge") {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .foregroundStyle(VaultTheme.textSecondary)
                            .font(.footnote)
                    }
                    .listRowBackground(VaultTheme.backgroundElevated)
                }
            } header: {
                Text("Vault")
            }

            Section {
                Button(role: .destructive) {
                    Haptics.mediumImpact()
                    do {
                        try auth.signOut()
                    } catch {
                        auth.reportIssue(error.localizedDescription)
                    }
                } label: {
                    Text("Sign out")
                }
                .listRowBackground(VaultTheme.backgroundElevated)
            }
        }
        .scrollContentBackground(.hidden)
        .background(VaultTheme.backgroundDeep.ignoresSafeArea())
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.large)
        .alert("Account", isPresented: Binding(get: {
            auth.lastErrorMessage != nil
        }, set: { newValue in
            if !newValue { auth.consumeErrorMessage() }
        })) {
            Button("OK", role: .cancel) {
                auth.consumeErrorMessage()
            }
        } message: {
            Text(auth.lastErrorMessage ?? "")
        }
    }
}

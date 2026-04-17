import SwiftUI

struct EmailAuthSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthViewModel.self) private var auth

    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case create = "Create Account"

        var id: String { rawValue }
    }

    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(VaultTheme.backgroundElevated)

                Section {
                    TextField("Email", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    SecureField("Password", text: $password)
                        .textContentType(mode == .create ? .newPassword : .password)
                } header: {
                    Text("Credentials")
                }
                .listRowBackground(VaultTheme.backgroundElevated)

                if mode == .create {
                    Section {
                        TextField("Display name", text: $displayName)
                            .textContentType(.name)
                    } header: {
                        Text("Profile")
                    }
                    .listRowBackground(VaultTheme.backgroundElevated)
                }
            }
            .scrollContentBackground(.hidden)
            .background(VaultTheme.backgroundDeep)
            .navigationTitle("Email")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        Haptics.lightImpact()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(mode == .create ? "Create" : "Sign In") {
                        Haptics.mediumImpact()
                        Task {
                            switch mode {
                            case .signIn:
                                await auth.signInWithEmail(email: email, password: password)
                            case .create:
                                await auth.createAccountWithEmail(email: email, password: password, displayName: displayName)
                            }

                            if auth.isSignedIn {
                                dismiss()
                            }
                        }
                    }
                    .disabled(email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(VaultTheme.neonBlue)
        .alert("Sign-in", isPresented: Binding(get: {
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

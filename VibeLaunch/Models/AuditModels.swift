import Foundation
import SwiftUI
import CryptoKit
import Security

struct AppFeature: Identifiable, Codable {
    var id: UUID = UUID()
    let name: String
    let icon: String
    var isEnabled: Bool
    var requirements: [Requirement]
}

struct Requirement: Identifiable, Codable {
    var id: UUID = UUID()
    let title: String
    let detail: String
    let icon: String
    var isCompleted: Bool = false
}

// MARK: - Sample Data

extension AppFeature {
    static var defaults: [AppFeature] {
        [
            AppFeature(
                name: "User Accounts",
                icon: "person.crop.circle.fill",
                isEnabled: true,
                requirements: [
                    Requirement(title: "Account Deletion", detail: "You must provide an in-app Account Deletion button per Apple guidelines.", icon: "trash.circle.fill"),
                    Requirement(title: "Privacy Policy", detail: "A link to your Privacy Policy must be accessible from within the app and on the App Store page.", icon: "lock.shield.fill"),
                    Requirement(title: "Sign in with Apple", detail: "If you offer third-party social login, you must also offer Sign in with Apple.", icon: "apple.logo")
                ]
            ),
            AppFeature(
                name: "In-App Purchases",
                icon: "creditcard.fill",
                isEnabled: true,
                requirements: [
                    Requirement(title: "Restore Purchases", detail: "You must provide a 'Restore Purchases' button and a link to Terms of Use (EULA).", icon: "arrow.clockwise.circle.fill"),
                    Requirement(title: "Subscription Info", detail: "Clearly display subscription price, duration, and auto-renewal terms before purchase.", icon: "doc.text.fill")
                ]
            ),
            AppFeature(
                name: "Location Tracking",
                icon: "location.fill",
                isEnabled: true,
                requirements: [
                    Requirement(title: "Usage Description", detail: "Add NSLocationWhenInUseUsageDescription to Info.plist with a clear human-readable reason.", icon: "text.bubble.fill"),
                    Requirement(title: "Background Mode", detail: "If using background location, you must justify it in App Review notes and enable the capability.", icon: "antenna.radiowaves.left.and.right")
                ]
            ),
            AppFeature(
                name: "External Links",
                icon: "link.circle.fill",
                isEnabled: true,
                requirements: [
                    Requirement(title: "In-App Browser", detail: "External links should open in SFSafariViewController or clearly indicate leaving the app.", icon: "safari.fill"),
                    Requirement(title: "No Payment Bypass", detail: "Links must not direct users to external payment methods that circumvent Apple's IAP system.", icon: "exclamationmark.triangle.fill")
                ]
            )
        ]
    }
}

enum PromptCategory: String, Codable, CaseIterable, Identifiable {
    case legal = "Legal"
    case marketing = "Marketing"
    case bugFix = "Bug Fix"
    case release = "Release Notes"

    var id: String { rawValue }
}

struct PromptTemplate: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var category: PromptCategory
    var body: String
    var isFavorite: Bool = false
}

extension PromptTemplate {
    static var defaults: [PromptTemplate] {
        [
            PromptTemplate(
                title: "Privacy Policy Update",
                category: .legal,
                body: "We have updated our Privacy Policy to explain how we process usage analytics, crash logs, and support requests. Continued use of the app confirms acceptance of the updated policy."
            ),
            PromptTemplate(
                title: "Terms of Use / EULA Reference",
                category: .legal,
                body: "By using this application, you agree to our Terms of Use and End User License Agreement. Subscription terms, renewal details, and cancellation instructions are available in-app and in Settings."
            ),
            PromptTemplate(
                title: "App Review Notes (Location Usage)",
                category: .legal,
                body: "This app requests location access only to provide nearby recommendations and map personalization. Location is not sold or used for advertising. Users can disable location access at any time in iOS Settings."
            ),
            PromptTemplate(
                title: "Account Deletion Confirmation",
                category: .legal,
                body: "Your account deletion request has been submitted. Personal data will be removed in accordance with our policy. Some billing records may be retained where required by law."
            ),
            PromptTemplate(
                title: "Beta Invite",
                category: .marketing,
                body: "You're invited to test our latest beta. Try the new onboarding flow, performance improvements, and redesigned dashboard. Share feedback directly from the in-app support form."
            ),
            PromptTemplate(
                title: "Launch Day Announcement",
                category: .marketing,
                body: "Today we are launching the latest version of our app with a faster experience, improved stability, and a cleaner workflow for getting started. Update now and tell us what you think."
            ),
            PromptTemplate(
                title: "Feature Highlight Post",
                category: .marketing,
                body: "New in this release: smarter compliance tracking, a guided screenshot studio, and faster access to reusable release prompts. Built to help teams ship with confidence."
            ),
            PromptTemplate(
                title: "TestFlight Changelog",
                category: .marketing,
                body: "Thanks for testing! In this beta build we improved startup speed, fixed edge-case crashes, and polished the submission workflow. Please report issues with screenshots and repro steps."
            ),
            PromptTemplate(
                title: "Critical Crash Fix",
                category: .bugFix,
                body: "Fixed a startup crash affecting users on older devices when restoring cached session data. Added additional guard checks and safer migration behavior."
            ),
            PromptTemplate(
                title: "Hotfix Status Update",
                category: .bugFix,
                body: "We identified and resolved an issue affecting a subset of users. The fix has been validated internally and is now available in the latest build. Thank you for your patience."
            ),
            PromptTemplate(
                title: "Repro Steps Request",
                category: .bugFix,
                body: "Thanks for reporting this issue. To help us isolate the root cause, please share: device model, iOS version, app version, exact steps, expected behavior, and what happened instead."
            ),
            PromptTemplate(
                title: "Known Issue Notice",
                category: .bugFix,
                body: "Known issue: some users may see delayed sync status immediately after login. Workaround: pull to refresh once after initial load. Permanent fix is in progress."
            ),
            PromptTemplate(
                title: "What Is New",
                category: .release,
                body: "- Smarter app audit tracking\n- Faster screenshot workflow\n- New prompt vault search and favorites\n- Stability and performance improvements"
            ),
            PromptTemplate(
                title: "App Store Release Notes (Short)",
                category: .release,
                body: "Performance improvements, bug fixes, and a smoother submission workflow for teams preparing App Store releases."
            ),
            PromptTemplate(
                title: "App Store Release Notes (Detailed)",
                category: .release,
                body: "What's new in this version:\n- New compliance audit flow with submission readiness checks\n- Screenshot Studio with export presets\n- Prompt Vault upgrades for faster release communication\n- Stability fixes and UI refinements"
            ),
            PromptTemplate(
                title: "Internal Release Handoff",
                category: .release,
                body: "Release handoff summary:\n- Build: [BUILD_NUMBER]\n- Status: Ready for review\n- Risk level: Low/Medium/High\n- Rollback plan: [ROLLBACK_NOTE]\n- Owner on call: [NAME]"
            ),
            PromptTemplate(
                title: "Generate Core Logic",
                category: .release,
                body: "Build the primary functional logic for my app's main feature based on this description: [User Input]."
            ),
            PromptTemplate(
                title: "Add Account Deletion",
                category: .legal,
                body: "Write the SwiftUI code for a 'Delete Account' button that triggers a secure confirmation and wipes user data from my database."
            ),
            PromptTemplate(
                title: "Strip Alpha Channels",
                category: .release,
                body: "Process my uploaded PNG screenshots to remove all alpha channels and flatten them for Apple’s 24-bit requirements."
            ),
            PromptTemplate(
                title: "Create Privacy Policy",
                category: .legal,
                body: "Generate a full Privacy Policy document for an app that uses [Services] and does not share data with third parties."
            ),
            PromptTemplate(
                title: "Build Restore Purchases",
                category: .legal,
                body: "Create a 'Restore Purchases' button and the underlying logic to verify previous transactions with the App Store."
            ),
            PromptTemplate(
                title: "Fix Layout Overlap",
                category: .bugFix,
                body: "Analyze my UI code and refactor it so elements don't overlap on smaller devices like the iPhone SE."
            ),
            PromptTemplate(
                title: "Write App Store Description",
                category: .marketing,
                body: "Draft a professional, SEO-optimized App Store description and a list of 100 keywords for my [Niche] app."
            ),
            PromptTemplate(
                title: "Implement Dark Mode",
                category: .bugFix,
                body: "Replace all hardcoded hex colors in my code with Apple’s semantic system colors for automatic Dark Mode support."
            ),
            PromptTemplate(
                title: "Generate App Icon",
                category: .marketing,
                body: "Create a prompt for an AI image generator to produce a minimalist, high-resolution app icon based on [Theme]."
            ),
            PromptTemplate(
                title: "Add Loading Spinners",
                category: .bugFix,
                body: "Inject ProgressView logic into all my data-fetching functions so the user sees a loading state."
            ),
            PromptTemplate(
                title: "Setup Location Permissions",
                category: .legal,
                body: "Write the 'Purpose String' for my Info.plist explaining exactly why the app needs GPS access."
            ),
            PromptTemplate(
                title: "Audit for Rejections",
                category: .legal,
                body: "Scan my current code for 'Common Rejection' triggers like missing error handling or small touch targets."
            ),
            PromptTemplate(
                title: "Create Onboarding Flow",
                category: .release,
                body: "Build a 3-screen swipeable onboarding experience that explains the app's value to new users."
            ),
            PromptTemplate(
                title: "Write Reviewer Notes",
                category: .legal,
                body: "Draft a 'Notes for the Reviewer' message that includes demo credentials and explains the app's hidden features."
            ),
            PromptTemplate(
                title: "Generate Support URL",
                category: .legal,
                body: "Create the HTML and text for a simple 'Contact Support' webpage that I can host for my app."
            ),
            PromptTemplate(
                title: "Add Haptic Feedback",
                category: .release,
                body: "Integrate UINotificationFeedbackGenerator into my 'Success' and 'Error' states for tactile user feedback."
            ),
            PromptTemplate(
                title: "Format Screenshot Headlines",
                category: .marketing,
                body: "Generate 5 high-conversion headlines to overlay on my App Store marketing images."
            ),
            PromptTemplate(
                title: "Build Rate App Trigger",
                category: .release,
                body: "Write the logic to request an App Store review only after the user has completed their third successful action."
            ),
            PromptTemplate(
                title: "Standardize Navigation",
                category: .bugFix,
                body: "Refactor my view transitions to use a standard NavigationStack with professional-looking titles and back buttons."
            ),
            PromptTemplate(
                title: "Add Offline Warning",
                category: .bugFix,
                body: "Create a popup alert that triggers when the user loses internet connection, preventing them from trying to load data."
            ),
            PromptTemplate(
                title: "Setup Firebase Keys",
                category: .release,
                body: "Write the secure configuration code to link my app to my Firebase Google-Services.info file."
            ),
            PromptTemplate(
                title: "Create Data Labels",
                category: .legal,
                body: "List exactly which boxes I need to check in the 'App Privacy' section of App Store Connect based on my features."
            ),
            PromptTemplate(
                title: "Generate Version History",
                category: .release,
                body: "Write a 'What's New' update for version 1.1 that sounds professional and exciting for users."
            ),
            PromptTemplate(
                title: "Build Settings Menu",
                category: .release,
                body: "Create a standard iOS Settings list containing 'About,' 'Privacy Policy,' 'Support,' and 'Account Management' links."
            ),
            PromptTemplate(
                title: "Fix Safe Area Insets",
                category: .bugFix,
                body: "Modify my UI code so that no buttons or text are cut off by the 'Dynamic Island' or the home indicator."
            ),
            PromptTemplate(
                title: "Implement Accessibility",
                category: .bugFix,
                body: "Add descriptive accessibilityLabels to all my image-based buttons for VoiceOver users."
            ),
            PromptTemplate(
                title: "Write Demo Script",
                category: .marketing,
                body: "Create a step-by-step walkthrough script for me to follow if I need to record a video demo for Apple."
            ),
            PromptTemplate(
                title: "Handle API Timeouts",
                category: .bugFix,
                body: "Write a 'Retry' logic script for when my app's backend calls take longer than 10 seconds to respond."
            ),
            PromptTemplate(
                title: "Create Share App Logic",
                category: .release,
                body: "Add a 'Share with Friends' button that opens the native iOS Share Sheet with my app’s link."
            ),
            PromptTemplate(
                title: "Final Submission Audit",
                category: .legal,
                body: "Run a 50-point final check on my metadata, assets, and code to ensure everything is ready for the 'Submit' button."
            )
        ]
    }
}

struct ScreenshotTask: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var size: String
    var isCompleted: Bool = false
}

extension ScreenshotTask {
    static var defaults: [ScreenshotTask] {
        [
            ScreenshotTask(title: "iPhone 6.7\" screenshot set", size: "1290 x 2796"),
            ScreenshotTask(title: "iPhone 6.5\" screenshot set", size: "1242 x 2688"),
            ScreenshotTask(title: "iPad Pro 12.9\" screenshot set", size: "2048 x 2732"),
            ScreenshotTask(title: "App Store preview icon exports", size: "1024 x 1024")
        ]
    }
}

enum BuildStatus: String, Codable {
    case processing = "Processing"
    case readyToTest = "Ready to Test"
    case rejected = "Rejected"

    var symbol: String {
        switch self {
        case .processing: return "clock.fill"
        case .readyToTest: return "checkmark.circle.fill"
        case .rejected: return "xmark.octagon.fill"
        }
    }

    static func fromAppStoreState(_ state: String?) -> BuildStatus {
        guard let state else { return .processing }
        let normalized = state.lowercased()
        if normalized.contains("invalid") || normalized.contains("failed") || normalized.contains("rejected") {
            return .rejected
        }
        if normalized.contains("ready") || normalized.contains("valid") {
            return .readyToTest
        }
        return .processing
    }
}

struct BuildRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var version: String
    var buildNumber: String
    var uploadedAt: Date
    var status: BuildStatus
}

extension BuildRecord {
    static var defaults: [BuildRecord] {
        [
            BuildRecord(version: "1.0.0", buildNumber: "12", uploadedAt: .now.addingTimeInterval(-7200), status: .processing),
            BuildRecord(version: "0.9.3", buildNumber: "11", uploadedAt: .now.addingTimeInterval(-86400), status: .readyToTest),
            BuildRecord(version: "0.9.2", buildNumber: "10", uploadedAt: .now.addingTimeInterval(-172800), status: .rejected)
        ]
    }
}

enum AppStoreConnectError: LocalizedError {
    case missingCredentials
    case invalidPrivateKey
    case invalidURL
    case badResponse
    case unauthorized
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "Issuer ID, Key ID, and private key are required."
        case .invalidPrivateKey:
            return "Private key format is invalid. Paste the full .p8 key including BEGIN/END lines."
        case .invalidURL:
            return "Unable to construct App Store Connect request URL."
        case .badResponse:
            return "Unexpected App Store Connect response."
        case .unauthorized:
            return "Authentication failed. Check issuer ID, key ID, and private key."
        case .apiError(let message):
            return message
        }
    }
}

private struct AppStoreConnectBuildsResponse: Decodable {
    struct BuildItem: Decodable {
        struct Attributes: Decodable {
            let version: String?
            let uploadedDate: Date?
            let processingState: String?
        }

        let id: String
        let attributes: Attributes
    }

    let data: [BuildItem]
}

private struct JWTClaims: Encodable {
    let iss: String
    let iat: Int
    let exp: Int
    let aud: String
}

enum AppStoreConnectService {
    static func fetchBuilds(issuerId: String, keyId: String, privateKeyPem: String) async throws -> [BuildRecord] {
        let trimmedIssuer = issuerId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedKey = keyId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPem = privateKeyPem.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedIssuer.isEmpty, !trimmedKey.isEmpty, !trimmedPem.isEmpty else {
            throw AppStoreConnectError.missingCredentials
        }

        let token = try makeJWT(issuerId: trimmedIssuer, keyId: trimmedKey, privateKeyPem: trimmedPem)

        guard let url = URL(string: "https://api.appstoreconnect.apple.com/v1/builds?limit=50&sort=-uploadedDate") else {
            throw AppStoreConnectError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppStoreConnectError.badResponse
        }

        if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
            throw AppStoreConnectError.unauthorized
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
            throw AppStoreConnectError.apiError("App Store Connect error: \(message)")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            let isoWithFractional = ISO8601DateFormatter()
            isoWithFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = isoWithFractional.date(from: value) {
                return date
            }
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withInternetDateTime]
            if let date = iso.date(from: value) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(value)")
        }
        let payload = try decoder.decode(AppStoreConnectBuildsResponse.self, from: data)

        return payload.data.map { item in
            BuildRecord(
                version: item.attributes.version ?? "Unknown",
                buildNumber: item.id,
                uploadedAt: item.attributes.uploadedDate ?? .now,
                status: .fromAppStoreState(item.attributes.processingState)
            )
        }
    }

    private static func makeJWT(issuerId: String, keyId: String, privateKeyPem: String) throws -> String {
        let header: [String: String] = [
            "alg": "ES256",
            "kid": keyId,
            "typ": "JWT"
        ]

        let now = Int(Date().timeIntervalSince1970)
        let claims = JWTClaims(
            iss: issuerId,
            iat: now,
            exp: now + 60 * 15,
            aud: "appstoreconnect-v1"
        )

        let encoder = JSONEncoder()
        let headerData = try encoder.encode(header)
        let claimsData = try encoder.encode(claims)
        let signingInput = "\(base64URLEncode(headerData)).\(base64URLEncode(claimsData))"

        let keyMaterial = normalizePrivateKeyPEM(privateKeyPem)
        guard let key = try? P256.Signing.PrivateKey(pemRepresentation: keyMaterial) else {
            throw AppStoreConnectError.invalidPrivateKey
        }

        let signature = try key.signature(for: Data(signingInput.utf8)).rawRepresentation
        return "\(signingInput).\(base64URLEncode(signature))"
    }

    private static func normalizePrivateKeyPEM(_ value: String) -> String {
        if value.contains("BEGIN PRIVATE KEY") {
            return value
        }
        let body = value
            .replacingOccurrences(of: "\\n", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return "-----BEGIN PRIVATE KEY-----\n\(body)\n-----END PRIVATE KEY-----"
    }

    private static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

@MainActor
final class AppStateStore: ObservableObject {
    @Published var features: [AppFeature] = AppFeature.defaults {
        didSet { persist(features, for: Keys.features) }
    }
    @Published var prompts: [PromptTemplate] = PromptTemplate.defaults {
        didSet { persist(prompts, for: Keys.prompts) }
    }
    @Published var screenshotTasks: [ScreenshotTask] = ScreenshotTask.defaults {
        didSet { persist(screenshotTasks, for: Keys.screenshotTasks) }
    }
    @Published var builds: [BuildRecord] = BuildRecord.defaults {
        didSet { persist(builds, for: Keys.builds) }
    }
    @Published var issuerId: String = "" {
        didSet { userDefaults.set(issuerId, forKey: Keys.issuerId) }
    }
    @Published var keyId: String = "" {
        didSet { userDefaults.set(keyId, forKey: Keys.keyId) }
    }
    @Published var privateKeySnippet: String = ""
    @Published var hasStoredPrivateKey = false
    @Published var cloudSyncError: String?

    private enum Keys {
        static let features = "vibelaunch.features"
        static let prompts = "vibelaunch.prompts"
        static let screenshotTasks = "vibelaunch.screenshotTasks"
        static let builds = "vibelaunch.builds"
        static let issuerId = "vibelaunch.issuerId"
        static let keyId = "vibelaunch.keyId"
        static let privateKeyLegacy = "vibelaunch.privateKeySnippet"
    }

    private let userDefaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init() {
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
        hydrate()
    }

    func resetAudit() {
        features = AppFeature.defaults
    }

    func restorePromptLibrary() {
        prompts = PromptTemplate.defaults
    }

    func refreshBuilds() async {
        do {
            let keyToUse = privateKeySnippet.isEmpty ? (KeychainCredentialStore.shared.loadPrivateKey() ?? "") : privateKeySnippet
            let result = try await AppStoreConnectService.fetchBuilds(
                issuerId: issuerId,
                keyId: keyId,
                privateKeyPem: keyToUse
            )
            builds = result.sorted { $0.uploadedAt > $1.uploadedAt }
            cloudSyncError = nil
        } catch {
            cloudSyncError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func saveCloudCredentials() {
        let trimmed = privateKeySnippet.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        do {
            try KeychainCredentialStore.shared.savePrivateKey(trimmed)
            hasStoredPrivateKey = true
            cloudSyncError = nil
        } catch {
            cloudSyncError = "Unable to securely save private key."
        }
    }

    func removeSavedCloudCredentials() {
        do {
            try KeychainCredentialStore.shared.deletePrivateKey()
            privateKeySnippet = ""
            hasStoredPrivateKey = false
            cloudSyncError = nil
        } catch {
            cloudSyncError = "Unable to remove saved private key."
        }
    }

    private func hydrate() {
        features = decode([AppFeature].self, for: Keys.features) ?? AppFeature.defaults
        prompts = decode([PromptTemplate].self, for: Keys.prompts) ?? PromptTemplate.defaults
        mergeMissingPromptTemplates()
        screenshotTasks = decode([ScreenshotTask].self, for: Keys.screenshotTasks) ?? ScreenshotTask.defaults
        builds = decode([BuildRecord].self, for: Keys.builds) ?? BuildRecord.defaults
        issuerId = userDefaults.string(forKey: Keys.issuerId) ?? ""
        keyId = userDefaults.string(forKey: Keys.keyId) ?? ""
        if let legacyValue = userDefaults.string(forKey: Keys.privateKeyLegacy), !legacyValue.isEmpty {
            try? KeychainCredentialStore.shared.savePrivateKey(legacyValue)
            userDefaults.removeObject(forKey: Keys.privateKeyLegacy)
        }
        privateKeySnippet = KeychainCredentialStore.shared.loadPrivateKey() ?? ""
        hasStoredPrivateKey = !privateKeySnippet.isEmpty
    }

    private func persist<T: Codable>(_ value: T, for key: String) {
        guard let data = try? encoder.encode(value) else { return }
        userDefaults.set(data, forKey: key)
    }

    private func decode<T: Codable>(_ type: T.Type, for key: String) -> T? {
        guard let data = userDefaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func mergeMissingPromptTemplates() {
        let existingTitles = Set(prompts.map(\.title))
        let missing = PromptTemplate.defaults.filter { !existingTitles.contains($0.title) }
        guard !missing.isEmpty else { return }
        prompts.append(contentsOf: missing)
    }
}

private final class KeychainCredentialStore {
    static let shared = KeychainCredentialStore()
    private init() {}

    private let service = "com.example.vibelaunch"
    private let account = "appstoreconnect.privatekey"

    func savePrivateKey(_ value: String) throws {
        let data = Data(value.utf8)
        let baseQuery: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]

        let status = SecItemCopyMatching(baseQuery as CFDictionary, nil)
        if status == errSecSuccess {
            let update: [CFString: Any] = [kSecValueData: data]
            let updateStatus = SecItemUpdate(baseQuery as CFDictionary, update as CFDictionary)
            guard updateStatus == errSecSuccess else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(updateStatus)) }
            return
        }

        var createQuery = baseQuery
        createQuery[kSecValueData] = data
        let addStatus = SecItemAdd(createQuery as CFDictionary, nil)
        guard addStatus == errSecSuccess else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(addStatus)) }
    }

    func loadPrivateKey() -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func deletePrivateKey() throws {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}

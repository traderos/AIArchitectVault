import Foundation
import FirebaseCore

enum FirebaseBootstrap {
    private static var didConfigure = false

    /// Configures Firebase when a real `GoogleService-Info.plist` is present (not the repo template).
    static func configureIfNeeded() {
        guard !didConfigure else { return }

        guard
            let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
            let dict = NSDictionary(contentsOfFile: path) as? [String: Any],
            let projectId = dict["PROJECT_ID"] as? String
        else {
            return
        }

        let isTemplate = projectId.contains("replace-with-your-project")
        guard !isTemplate else { return }

        FirebaseApp.configure()
        didConfigure = true
    }

    static var isConfigured: Bool {
        FirebaseApp.app() != nil
    }
}

import Foundation

/// Local-first seed content for the vault. Firestore documents with matching `id` override these entries when present.
enum VaultData {
    static let resources: [VaultResource] = [
        VaultResource(
            id: "firebase-setup-prompt",
            title: "The Firebase Setup Prompt",
            category: .promptLibrary,
            summary: "A production-grade prompt to scaffold Firebase Auth, Firestore rules, and sync-ready models.",
            content: """
            You are a senior iOS engineer. Design a Firebase integration for a SwiftUI app using Firebase Auth (Apple, Google, Email/Password) and Firestore.

            Requirements:
            - Use `@MainActor` services with clear separation: AuthSession, FirestoreUserProfileService, and a repository that merges local JSON seed data with remote documents keyed by `id`.
            - Model `UserProfile` with `displayName: String` and `joinedAt` using server timestamps on first write only.
            - Firestore paths: `users/{uid}` and `vault_resources/{resourceId}`.
            - Include security rules that restrict `users/{uid}` writes to the owner and allow authenticated reads of `vault_resources` where appropriate.
            - Provide Swift snippets for sign-in flows, nonce handling for Sign in with Apple, and resilient offline reads.

            Deliver: architecture outline, data contracts, and the minimum SwiftUI wiring to gate the UI on `Auth.auth().currentUser`.
            """,
            tags: ["firebase", "auth", "firestore", "swiftui"],
            linkURL: nil,
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "testflight-checklist",
            title: "The TestFlight Checklist",
            category: .assetStash,
            summary: "Ship-ready checklist for builds, privacy strings, and review notes.",
            content: """
            TestFlight Launch Checklist

            Build hygiene
            - Archive with Release configuration; confirm version/build bump.
            - Strip debug logging and feature flags for production paths.
            - Validate dSYMs upload for crash symbolication.

            App Store Connect
            - Export Compliance: answer encryption questions accurately.
            - App Privacy: declare data linked to the user (Auth, analytics if any).
            - Beta App Description: concise “what to test” plus known limitations.

            Device coverage
            - Smoke test on oldest supported OS version.
            - Verify push (if used), background modes, and Sign in with Apple on device.

            Reviewer friction reducers
            - Demo account credentials in Review Notes if login is required.
            - Deep link or QR to the primary test scenario.

            Common rejection avoidances
            - Remove placeholder content and broken links.
            - Ensure permission prompts match Info.plist usage strings.
            """,
            tags: ["testflight", "shipping", "qa"],
            linkURL: URL(string: "https://developer.apple.com/testflight/"),
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "cursor-debugging-tips",
            title: "Cursor Debugging Tips",
            category: .debugger,
            summary: "Fast loops for isolating agent edits, build failures, and flaky CI.",
            content: """
            Cursor / Agent Debugging Playbook

            1) Shrink the repro
            - Capture the exact file + symbol + failing command (xcodebuild lane, swift test, etc.).
            - Re-run with `-quiet` off to preserve compiler breadcrumbs.

            2) Diff discipline
            - If a change is wrong, revert the hunk rather than layering fixes.
            - Prefer one logical commit per fix so bisect stays meaningful.

            3) SwiftPM + Xcode mismatches
            - Clean DerivedData when resources change: `rm -rf ~/Library/Developer/Xcode/DerivedData/*`.
            - If Package.resolved drifts, reset packages in Xcode.

            4) Firebase local vs cloud
            - Confirm `GoogleService-Info.plist` bundle membership.
            - Verify bundle ID matches Firebase iOS app entry.

            5) Performance mindset
            - Measure before optimizing: Instruments > Time Profiler for hot SwiftUI bodies.
            - Avoid `onAppear` network storms; debounce search and paginate lists.

            6) Agent prompts that work
            - Ask for “minimal diff, match existing style, no drive-by refactors.”
            - Request “list files touched” + “risks” in the final response.
            """,
            tags: ["cursor", "xcode", "workflow"],
            linkURL: URL(string: "https://cursor.com/docs"),
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "swiftui-performance-pass",
            title: "SwiftUI Performance Pass Prompt",
            category: .promptLibrary,
            summary: "Prompt an AI to audit SwiftUI render cost and state boundaries.",
            content: """
            Audit this SwiftUI module for performance. Identify:
            - Expensive work inside `body` or non-lazy containers.
            - State that should be `@Observable` / narrowed with `@Bindable`.
            - List rendering that should be `LazyVStack` / pagination.
            - Images that need resizing/caching.

            Return a prioritized patch list with code references and rationale.
            """,
            tags: ["swiftui", "performance"],
            linkURL: nil,
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "xcode-ld-symbols",
            title: "Fix: Undefined symbols for architecture arm64",
            category: .debugger,
            summary: "Linker errors after adding SPM packages or bridging headers.",
            content: """
            Undefined symbols for architecture arm64

            Likely causes
            - Missing product linkage in the app target (SPM product not added).
            - Obj-C category/extension without `-ObjC` (older setups) or missing `-lc++`.
            - Mixing static libs with duplicated symbols.

            Fix path
            1) Target > General > Frameworks: ensure SPM products are “Embed & Sign” only when required (most SPM is do not embed).
            2) Clean build folder; delete DerivedData.
            3) If C++/Firebase: ensure minimum iOS deployment matches package requirements.
            4) For GoogleSignIn: confirm URL types include `REVERSED_CLIENT_ID`.

            Verification
            - `nm` on the built binary for expected symbols (advanced).
            - Re-archive after package upgrades.
            """,
            tags: ["xcode", "linker", "spm"],
            linkURL: nil,
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "testflight-crash-trap",
            title: "Fix: TestFlight crash on launch (dyld)",
            category: .debugger,
            summary: "Dyld aborts, missing frameworks, and signing pitfalls.",
            content: """
            TestFlight crash on launch (dyld)

            Checklist
            - Ensure embedded frameworks are consistent across Debug/Release.
            - Watch for `@rpath` issues when copying dylibs manually.
            - If using Firebase, verify `FirebaseApp.configure()` runs before any Firebase API.

            Signing
            - Distribution provisioning must include required capabilities (Sign in with Apple, Associated Domains, etc.).

            Isolation
            - Open the crash report in Xcode Organizer > Crashes.
            - If crash is immediate, suspect dyld or early `fatalError` in `App.init`.
            """,
            tags: ["testflight", "dyld", "crash"],
            linkURL: nil,
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "design-asset-stash",
            title: "Elite UI Kits & Iconography",
            category: .assetStash,
            summary: "Curated starting points for dark, neon-accented product UI.",
            content: """
            Asset Stash — Design References

            - SF Symbols app for hierarchy-consistent iconography.
            - Human Interface Guidelines: Materials, contrast, and motion.
            - Build a small design token file (colors, radii, shadows) and reuse everywhere.

            Tip: Pair deep charcoal surfaces with single-hue neon accents and avoid rainbow gradients for premium feel.
            """,
            tags: ["design", "sf-symbols", "ui"],
            linkURL: URL(string: "https://developer.apple.com/sf-symbols/"),
            videoEmbedURL: nil
        ),
        VaultResource(
            id: "video-masterclass-swiftui",
            title: "SwiftUI App Architecture (YouTube)",
            category: .videoMasterclass,
            summary: "NavigationStack, feature modules, and dependency injection.",
            content: """
            Video: SwiftUI App Architecture

            Use the embedded player in-app, or open the link on YouTube for chapters and timestamps.

            Study focus
            - Where state lives (feature vs global)
            - Router patterns and deep links
            - Testing seams without UI entanglement
            """,
            tags: ["swiftui", "architecture", "video"],
            linkURL: URL(string: "https://www.youtube.com/watch?v=Gq7Jx0P_9Kw"),
            videoEmbedURL: URL(string: "https://www.youtube.com/embed/Gq7Jx0P_9Kw")
        ),
        VaultResource(
            id: "video-masterclass-firebase",
            title: "Firestore Modeling for Mobile (Vimeo)",
            category: .videoMasterclass,
            summary: "Collections vs subcollections, security rules mindset, denormalization.",
            content: """
            Video: Firestore Modeling for Mobile

            This placeholder uses Vimeo’s player embed pattern. Replace `VIDEO_ID` in `videoEmbedURL` with your chosen masterclass.

            Modeling mantra
            - Optimize reads for your actual UI screens.
            - Prefer stable document IDs for merge-friendly offline caches.
            """,
            tags: ["firestore", "video", "data"],
            linkURL: URL(string: "https://vimeo.com/76979871"),
            videoEmbedURL: URL(string: "https://player.vimeo.com/video/76979871")
        ),
        VaultResource(
            id: "prompt-security-review",
            title: "Security Review Prompt (iOS Client + Cloud)",
            category: .promptLibrary,
            summary: "Ask an AI to stress-test your client and Firestore rules together.",
            content: """
            Perform a security review of my iOS app’s client code and Firestore security rules.

            Threat model
            - Authenticated user privilege escalation
            - Token leakage in logs
            - Insecure deep links
            - Client-side-only “checks” that must be enforced server-side

            Output
            - Ranked findings with exploit sketches
            - Concrete rule snippets and Swift changes
            - A test matrix for Auth edge cases (revoked sessions, account deletion)
            """,
            tags: ["security", "firestore", "prompt"],
            linkURL: nil,
            videoEmbedURL: nil
        ),
    ]
}

import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Firestore-backed user profile at `users/{uid}`.
///
/// Fields:
/// - `displayName` (string)
/// - `joinedAt` (timestamp, set once)
@MainActor
final class FirestoreProfileService {
    func ensureUserProfile(displayName: String) async throws {
        guard FirebaseBootstrap.isConfigured else { return }
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let ref = db.collection("users").document(uid)
        let snapshot = try await ref.getDocument()

        if snapshot.exists {
            try await ref.setData(
                [
                    "displayName": displayName,
                ],
                merge: true
            )
            return
        }

        try await ref.setData(
            [
                "displayName": displayName,
                "joinedAt": FieldValue.serverTimestamp(),
            ]
        )
    }

    func fetchUserProfile() async throws -> UserProfile? {
        guard FirebaseBootstrap.isConfigured else { return nil }
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users").document(uid).getDocument()
        guard let data = snapshot.data() else { return nil }

        let name = (data["displayName"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = (name?.isEmpty == false) ? name! : "Architect"

        let joined: Date
        if let ts = data["joinedAt"] as? Timestamp {
            joined = ts.dateValue()
        } else {
            joined = Date()
        }

        return UserProfile(displayName: displayName, joinedAt: joined)
    }
}

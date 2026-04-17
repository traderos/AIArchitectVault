import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Local-first repository: seed data from `VaultData` is always available; Firestore documents in
/// `vault_resources/{id}` override matching IDs once authenticated.
@MainActor
@Observable
final class VaultRepository {
    private(set) var mergedResources: [VaultResource] = VaultData.resources
    private(set) var lastCloudSyncDate: Date?

    private var cloudResourcesByID: [String: VaultResource] = [:]
    private var listener: ListenerRegistration?

    func startCloudSyncIfPossible() {
        guard FirebaseBootstrap.isConfigured else { return }
        guard Auth.auth().currentUser != nil else { return }

        listener?.remove()
        let db = Firestore.firestore()
        listener = db.collection("vault_resources").addSnapshotListener { [weak self] snapshot, error in
            guard let self else { return }
            Task { @MainActor in
                if let error {
                    // Keep local data; surface via lastCloudSyncDate unchanged.
                    print("VaultRepository listener error: \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else { return }

                var next: [String: VaultResource] = [:]
                for doc in documents {
                    if let resource = VaultResource(firestoreData: doc.data(), documentID: doc.documentID) {
                        next[resource.id] = resource
                    }
                }

                self.cloudResourcesByID = next
                self.rebuildMerged()
                self.lastCloudSyncDate = Date()
            }
        }
    }

    func stopCloudSync() {
        listener?.remove()
        listener = nil
        cloudResourcesByID = [:]
        rebuildMerged()
        lastCloudSyncDate = nil
    }

    func resource(id: String) -> VaultResource? {
        mergedResources.first { $0.id == id }
    }

    func resources(in category: VaultCategory) -> [VaultResource] {
        mergedResources.filter { $0.category == category }
    }

    private func rebuildMerged() {
        let local = VaultData.resources
        var byID: [String: VaultResource] = Dictionary(uniqueKeysWithValues: local.map { ($0.id, $0) })
        for (id, cloud) in cloudResourcesByID {
            byID[id] = cloud
        }
        mergedResources = byID.values.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}

import Foundation

@MainActor
@Observable
final class BookmarkStore {
    private let key = "vault.bookmarked.ids"

    private(set) var bookmarkedIDs: Set<String> = []

    init() {
        if let stored = UserDefaults.standard.array(forKey: key) as? [String] {
            bookmarkedIDs = Set(stored)
        }
    }

    func isBookmarked(id: String) -> Bool {
        bookmarkedIDs.contains(id)
    }

    func toggle(id: String) {
        if bookmarkedIDs.contains(id) {
            bookmarkedIDs.remove(id)
        } else {
            bookmarkedIDs.insert(id)
        }
        persist()
    }

    private func persist() {
        UserDefaults.standard.set(Array(bookmarkedIDs), forKey: key)
    }
}

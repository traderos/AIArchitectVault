import Foundation

struct UserProfile: Codable, Hashable, Equatable {
    var displayName: String
    var joinedAt: Date
}

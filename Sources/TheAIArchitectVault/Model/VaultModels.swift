import Foundation

enum VaultCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case promptLibrary
    case debugger
    case assetStash
    case videoMasterclass

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .promptLibrary: "Prompt Library"
        case .debugger: "The Debugger"
        case .assetStash: "Asset Stash"
        case .videoMasterclass: "Video Masterclass"
        }
    }

    var symbolName: String {
        switch self {
        case .promptLibrary: "text.book.closed.fill"
        case .debugger: "ladybug.fill"
        case .assetStash: "square.grid.2x2.fill"
        case .videoMasterclass: "play.rectangle.fill"
        }
    }
}

struct VaultResource: Identifiable, Hashable, Codable {
    var id: String
    var title: String
    var category: VaultCategory
    var summary: String
    var content: String
    var tags: [String]
    var linkURL: URL?
    var videoEmbedURL: URL?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case category
        case summary
        case content
        case tags
        case linkURL
        case videoEmbedURL
    }
}

extension VaultResource {
    var shareText: String {
        var parts: [String] = [title, "", summary, "", content]
        if let linkURL {
            parts.append(contentsOf: ["", linkURL.absoluteString])
        }
        return parts.joined(separator: "\n")
    }
}

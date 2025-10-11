import Foundation
import UIKit

struct Post {
    let id: UUID
    let userId: UUID
    let userName: String
    let userAvatar: UIImage?
    var content: String
    var emoji: String?
    let imageData: Data?        // ← 画像データ（追加）
    let timestamp: Date
    let distance: String
    var reactions: Reactions
    var userReaction: ReactionType?
    var comments: [Comment]

    init(
        id: UUID = UUID(),
        userId: UUID = UUID(),
        userName: String,
        userAvatar: UIImage? = nil,
        content: String,
        emoji: String? = nil,
        imageData: Data? = nil,
        timestamp: Date = Date(),
        distance: String,
        reactions: Reactions = Reactions(),
        userReaction: ReactionType? = nil,
        comments: [Comment] = []
    ) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userAvatar = userAvatar ?? UIImage(systemName: "person.fill")
        self.content = content
        self.emoji = emoji
        self.imageData = imageData
        self.timestamp = timestamp
        self.distance = distance
        self.reactions = reactions
        self.userReaction = userReaction
        self.comments = comments
    }
    
    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
    
    
}

struct Reactions {
    var like: Int = 0
    var clap: Int = 0
    var flower: Int = 0
}

enum ReactionType: String {
    case like
    case clap
    case flower
}

import Foundation
import UIKit

struct Post {
    let id: Int
    let userId: String
    let userName: String
    let userAvatar: UIImage?
    var content: String
    let imageData: UIImage?        // ← 画像データ（追加）
    var likeCount: Int
    var commentCount: Int
    

    init(
        id: Int,
        userId: String,
        userName: String,
        userAvatar: UIImage? = nil,
        content: String,
        imageData: UIImage? = nil,
        likeCount: Int,
        commentCount: Int
    ) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userAvatar = userAvatar ?? UIImage(systemName: "person.fill")
        self.content = content
        self.imageData = imageData
        self.likeCount = likeCount
        self.commentCount = commentCount
    }
    
//    var relativeTime: String {
//        let formatter = RelativeDateTimeFormatter()
//        formatter.unitsStyle = .full
//        formatter.locale = Locale(identifier: "ja_JP")
//        return formatter.localizedString(for: timestamp, relativeTo: Date())
//    }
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

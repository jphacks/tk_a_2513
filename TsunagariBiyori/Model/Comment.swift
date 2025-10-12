import Foundation
import UIKit

struct Comment: Identifiable {
    let id: UUID
    let userId: UUID
    let userName: String
    let userAvatar: UIImage?
    let text: String
    let timestamp: Date

    init(
        id: UUID = UUID(),
        userId: UUID = UUID(),
        userName: String,
        userAvatar: UIImage? = nil,
        text: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userAvatar = userAvatar ?? UIImage(systemName: "person.fill")
        self.text = text
        self.timestamp = timestamp
    }
    
    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

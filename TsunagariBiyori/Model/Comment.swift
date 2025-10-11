import Foundation

struct Comment: Identifiable {
    let id: UUID
    let userId: UUID
    let userName: String
    let userAvatar: String
    let text: String
    let timestamp: Date
    
    init(
        id: UUID = UUID(),
        userId: UUID = UUID(),
        userName: String,
        userAvatar: String,
        text: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.userName = userName
        self.userAvatar = userAvatar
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

import Foundation

struct User: Identifiable {
    let id: UUID
    let name: String
    let avatar: String
    
    init(
        id: UUID = UUID(),
        name: String,
        avatar: String
    ) {
        self.id = id
        self.name = name
        self.avatar = avatar
    }
}

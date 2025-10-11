import Foundation
import UIKit

struct User: Identifiable, Codable {
    let id: UUID
    let uid: String?
    let name: String
    let avatar: UIImage?
    let profileUrl: String?
    let latitude: Double?
    let longitude: Double?

    init(
        id: UUID = UUID(),
        uid: String? = nil,
        name: String,
        avatar: UIImage? = nil,
        profileUrl: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil
    ) {
        self.id = id
        self.uid = uid
        self.name = name
        self.avatar = avatar
        self.profileUrl = profileUrl
        self.latitude = latitude
        self.longitude = longitude
    }

    enum CodingKeys: String, CodingKey {
        case id
        case uid
        case name
        case profileUrl = "profile_url"
        case latitude
        case longitude
    }

    // UIImageはCodableではないため、カスタムエンコード/デコードを実装
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        uid = try container.decodeIfPresent(String.self, forKey: .uid)
        name = try container.decode(String.self, forKey: .name)
        profileUrl = try container.decodeIfPresent(String.self, forKey: .profileUrl)
        latitude = try container.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try container.decodeIfPresent(Double.self, forKey: .longitude)
        avatar = nil // APIレスポンスからは画像データは直接取得しない
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(uid, forKey: .uid)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(profileUrl, forKey: .profileUrl)
        try container.encodeIfPresent(latitude, forKey: .latitude)
        try container.encodeIfPresent(longitude, forKey: .longitude)
    }
}

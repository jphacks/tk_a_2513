import Foundation
import UIKit

struct User: Identifiable, Codable {
    let id: String
    let name: String
    let avatar: UIImage?
    let profileUrl: String?
    let latitude: Double?
    let longitude: Double?

    init(
        id: String,
        name: String,
        avatar: UIImage? = nil,
        profileUrl: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.avatar = avatar
        self.profileUrl = profileUrl
        self.latitude = latitude
        self.longitude = longitude
    }

    enum CodingKeys: String, CodingKey {
        case id = "uid"
        case name
        case profileUrl = "profile_url"
        case latitude
        case longitude
    }

    // UIImageはCodableではないため、カスタムエンコード/デコードを実装
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? ""
        name = try container.decode(String.self, forKey: .name)
        profileUrl = try container.decodeIfPresent(String.self, forKey: .profileUrl)
        latitude = try container.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try container.decodeIfPresent(Double.self, forKey: .longitude)
        avatar = nil // APIレスポンスからは画像データは直接取得しない
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(profileUrl, forKey: .profileUrl)
        try container.encodeIfPresent(latitude, forKey: .latitude)
        try container.encodeIfPresent(longitude, forKey: .longitude)
    }
}

import Foundation
import UIKit

// MARK: - API Request
struct CreateUserRequest: Codable {
    let name: String
    let profileUrl: String
    let latitude: Double
    let longitude: Double

    enum CodingKeys: String, CodingKey {
        case name
        case profileUrl = "profile_url"
        case latitude
        case longitude
    }
}

struct FetchUserRequest: Codable {
    let uid: String
}

// MARK: - API Response
struct CreateUserResponse: Codable {
    let message: String
    let user: UserData
}

struct FetchUserResponse: Codable {
    let message: String
    let user: UserData
}

struct UserData: Codable {
    let uid: String
    let name: String
    let profileUrl: String
    let latitude: Double?
    let longitude: Double?

    enum CodingKeys: String, CodingKey {
        case uid
        case name
        case profileUrl = "profile_url"
        case latitude
        case longitude
    }
}

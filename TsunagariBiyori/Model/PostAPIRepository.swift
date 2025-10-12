struct FetchPostRequest: Codable {
    let userId: String
    let page: Int
    let limit: Int

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case page
        case limit
    }
}

struct PostRequest: Codable {
    let user_id: String
    let content: String
    let image_url: String
}

// MARK: - API Response
struct FetchPostResponse: Codable {
    let message: String
    let data: data
}

struct data: Codable {
    let posts: [PostData]
    let total: Int
    let page: Int
    let limit: Int
    let total_pages: Int
}

struct PostData: Codable {
    let id: Int
    let user_id: String
    let content: String
    let image_url: String
    let like: Int
    let comment: Int
}

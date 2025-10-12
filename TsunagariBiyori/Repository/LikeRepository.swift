import Foundation

protocol LikeRepositoryProtocol {
    func toggleLike(post_id: Int, user_id: String) async throws -> LikeToggleResponse

    func fetchStatus(post_id: Int, user_id: String) async throws -> LikeStateResponse
}

class LikeRepository: LikeRepositoryProtocol {
    static let shared = LikeRepository()
    
    func toggleLike(post_id: Int, user_id: String) async throws -> LikeToggleResponse {
        let env = try! LoadEnv()
        var rawURL: String = env.value("TUNAGARI_API_URL")!
        
        rawURL += "/likes/toggle"
        
        guard let url = URL(string: rawURL) else { throw LikeRepositoryError.invalidURL }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        guard let userId: String = UserDefaults.standard.string(forKey: UserDefaultsKey.userID) else {
            throw LikeRepositoryError.failedGetUserId
        }
        
        // リクエストボディを作成
        let requestBody = LikePOSTBody(
            user_id: userId,
            post_id: post_id,
        )
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            throw LikeRepositoryError.decodingError(error)
        }
        
        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw LikeRepositoryError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LikeRepositoryError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw LikeRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }
        
        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(LikeToggleResponse.self, from: data)
            return apiResponse
        } catch {
            throw LikeRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)" as! Error)
        }
    }
    
    func fetchStatus(post_id: Int, user_id: String) async throws -> LikeStateResponse {
        let env = try! LoadEnv()
        var rawURL: String = env.value("TUNAGARI_API_URL")!
        
        rawURL += "/likes/state"
        
        // URLにクエリパラメータを追加
        var urlComponents = URLComponents(string: rawURL)
        urlComponents?.queryItems = [
            URLQueryItem(name: "post_id", value: String(post_id)),
            URLQueryItem(name: "user_id", value: String(user_id)),
        ]
        
        
        guard let url = urlComponents?.url else { throw LikeRepositoryError.invalidURL }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw LikeRepositoryError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LikeRepositoryError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw LikeRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }
        
        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(LikeStateResponse.self, from: data)
            return apiResponse
        } catch {
            throw LikeRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)" as! Error)
        }
    }
}

// いいねのボティ
struct LikePOSTBody: Codable {
    var user_id: String
    var post_id: Int
}

// いいねした時のレスポンス
struct LikePOSTResponse: Codable {
    var data: data
    var message: String
    
    struct data: Codable {
        var id: Int
        var user_id: String
        var post_id: Int
        var content: String
    }
}

// いいね取得のレスポンス
struct LikeGETResponse: Codable {
    var data: data
    var message: String
    
    struct data: Codable {
        var comments: [comment]
        var total: Int
        var page: Int
        var limit: Int
        var total_pages: Int
        
        struct comment: Codable {
            var id: Int
            var user_id: String
            var post_id: Int
            var content: String
        }
    }
}

// エラー
enum LikeRepositoryError: Error {
    case invalidURL
    case failedGetUserId
    case networkError(Error)
    case invalidResponse
    case serverError(String)
    case decodingError(Error)
}

// Liketoggle
struct LikeToggleBody: Codable {
    var user_id: String
    var post_id: Int
}

// Likeresu
struct LikeToggleResponse: Codable {
    var data: data
    var message: String
    
    struct data: Codable {
        var message: String
        var liked: Bool
        var count: Int
    }
}


struct LikeStateResponse: Codable {
    var data: Bool
    var message: String
}


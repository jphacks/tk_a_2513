import Foundation
import UIKit

protocol PostRepositoryProtocol {
    func fetchPosts(userId: String, page: Int, limit: Int) async throws -> FetchPostResponse
    func post(userId: String, content: String, imageURL: String) async throws
}

class PostRepository: PostRepositoryProtocol {
    private let apiURL: String
    static let shared = PostRepository()

    enum PostRepositoryError: Error {
        case invalidURL
        case invalidResponse
        case decodingError(String)
        case serverError(String)
        case networkError(Error)
    }

    init() {
        // .envファイルからURLを読み込む（実際の実装では環境変数やConfig管理を使用）
        let env = try! LoadEnv()
        let baseURL = env.value("TUNAGARI_API_URL") ?? "https://example.com/api/"
        let rawURL = baseURL + "/posts/"

        // 不可視制御文字や空白文字を削除
        self.apiURL = rawURL
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()
            .components(separatedBy: CharacterSet(charactersIn: "\u{2069}")).joined() // 不可視制御文字を削除
    }

    /// ユーザー情報を作成するAPI
    /// - Parameters:
    ///   - userId: ユーザーID
    ///   - page: 取得回数
    ///   - limit: 一度に取得する数
    /// - Returns: 投稿されたデータ
    func fetchPosts(
        userId: String,
        page: Int,
        limit: Int
    ) async throws -> FetchPostResponse {
        // URLの不可視文字を再度チェック
        let cleanedURL = apiURL + "?user_id=\(userId)&page=\(page)&limit=\(limit)"
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()

        guard let url = URL(string: cleanedURL) else {
            throw PostRepositoryError.invalidURL
        }

        print("✅ Valid URL created: \(url)")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            print("❌ Network Error: \(error)")
            throw PostRepositoryError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid Response Type")
            throw PostRepositoryError.invalidResponse
        }

        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Server Error (\(httpResponse.statusCode)): \(errorMessage)")
            throw PostRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }

        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(FetchPostResponse.self, from: data)
            print("✅ Successfully decoded response")
            return apiResponse
        } catch {
            print("❌ Decoding Error: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("❌ Failed to decode JSON from: \(responseString)")
            }
            throw PostRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)")
        }
    }
    
    func post(userId: String, content: String, imageURL: String) async throws {
        let cleanedURL = apiURL
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()

        guard let url = URL(string: cleanedURL) else {
            throw PostRepositoryError.invalidURL
        }

        print("✅ Valid URL created: \(url)")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // リクエストボディを作成
        let requestBody = PostRequest(
            user_id: userId,
            content: content,
            image_url: imageURL
        )

        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ Encoding Error: \(error)")
            throw PostRepositoryError.decodingError("Failed to encode request: \(error.localizedDescription)")
        }

        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            print("❌ Network Error: \(error)")
            throw PostRepositoryError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid Response Type")
            throw PostRepositoryError.invalidResponse
        }

        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Server Error (\(httpResponse.statusCode)): \(errorMessage)")
            throw PostRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }
    }
}

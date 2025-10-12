import Foundation
import UIKit

class UserRepository {
    private let apiURL: String
    static let shared = UserRepository()

    enum UserRepositoryError: Error {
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
        let rawURL = baseURL + "/auth/"

        // 不可視制御文字や空白文字を削除
        self.apiURL = rawURL
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()
            .components(separatedBy: CharacterSet(charactersIn: "\u{2069}")).joined() // 不可視制御文字を削除
    }

    /// ユーザー情報を作成するAPI
    /// - Parameters:
    ///   - name: ユーザー名
    ///   - profileUrl: プロフィールURL
    ///   - latitude: 緯度
    ///   - longitude: 経度
    ///   - avatar: アバター画像（オプション）
    /// - Returns: 作成されたユーザー情報
    func createUser(
        name: String,
        profileUrl: String,
        latitude: Double,
        longitude: Double,
        avatar: UIImage? = nil
    ) async throws -> CreateUserResponse {
        // URLの不可視文字を再度チェック
        let cleanedURL = apiURL + "register"
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()

        guard let url = URL(string: cleanedURL) else {
            throw UserRepositoryError.invalidURL
        }

        print("✅ Valid URL created: \(url)")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // リクエストボディを作成
        let requestBody = CreateUserRequest(
            name: name,
            profileUrl: profileUrl,
            latitude: latitude,
            longitude: longitude
        )

        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ Encoding Error: \(error)")
            throw UserRepositoryError.decodingError("Failed to encode request: \(error.localizedDescription)")
        }

        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            print("❌ Network Error: \(error)")
            throw UserRepositoryError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid Response Type")
            throw UserRepositoryError.invalidResponse
        }

        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Server Error (\(httpResponse.statusCode)): \(errorMessage)")
            throw UserRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }

        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(CreateUserResponse.self, from: data)
            print("✅ Successfully decoded response")
            return apiResponse
        } catch {
            print("❌ Decoding Error: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("❌ Failed to decode JSON from: \(responseString)")
            }
            throw UserRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)")
        }
    }
    
    func fetchUser(userId: String) async throws -> FetchUserResponse {
        // URLの不可視文字を再度チェック
        let cleanedURL = apiURL + "login"
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .controlCharacters).joined()

        guard let url = URL(string: cleanedURL) else {
            throw UserRepositoryError.invalidURL
        }

        print("✅ Valid URL created: \(url)")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // リクエストボディを作成
        let requestBody = FetchUserRequest(
            uid: userId
        )

        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            print("❌ Encoding Error: \(error)")
            throw UserRepositoryError.decodingError("Failed to encode request: \(error.localizedDescription)")
        }

        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            print("❌ Network Error: \(error)")
            throw UserRepositoryError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Invalid Response Type")
            throw UserRepositoryError.invalidResponse
        }

        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Server Error (\(httpResponse.statusCode)): \(errorMessage)")
            throw UserRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }

        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(FetchUserResponse.self, from: data)
            print("✅ Successfully decoded response")
            return apiResponse
        } catch {
            print("❌ Decoding Error: \(error)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("❌ Failed to decode JSON from: \(responseString)")
            }
            throw UserRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)")
        }
    }
}

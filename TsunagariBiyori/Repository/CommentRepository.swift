//
//  CommentRepository.swift
//  TsunagariBiyori
//
//  Created by 大場史温 on 2025/10/12.
//

import Foundation

protocol CommentRepositoryProtocol {
    func postComment(post_id: Int, content:String) async throws -> CommentPOSTResponse
    
    func getComment(post_id: Int, page: Int, limit: Int) async throws -> CommentGETResponse
}

class CommentRepository: CommentRepositoryProtocol {
    static let shared = CommentRepository()
    
    func postComment(post_id: Int, content: String) async throws -> CommentPOSTResponse {
        let env = try! LoadEnv()
        let rawURL: String = env.value("REGISTER_API_URL")!
        
        guard let url = URL(string: rawURL) else { throw CommentRepositoryError.invalidURL }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        guard let userId: String = UserDefaults.standard.string(forKey: UserDefaultsKey.userID) else {
            throw CommentRepositoryError.failedGetUserId
        }
        
        // リクエストボディを作成
        let requestBody = CommentPOSTBody(
            user_id: userId,
            post_id: post_id,
            content: content
        )
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            throw CommentRepositoryError.decodingError(error)
        }
        
        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw CommentRepositoryError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw CommentRepositoryError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 || httpResponse.statusCode == 201 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw CommentRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }
        
        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(CommentPOSTResponse.self, from: data)
            return apiResponse
        } catch {
            throw CommentRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)" as! Error)
        }
    }

    func getComment(post_id: Int, page: Int, limit: Int) async throws -> CommentGETResponse {
        let env = try! LoadEnv()
        let rawURL: String = env.value("REGISTER_API_URL")!
        
        // URLにクエリパラメータを追加
        var urlComponents = URLComponents(string: rawURL)
        urlComponents?.queryItems = [
            URLQueryItem(name: "post_id", value: String(post_id)),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        
        guard let url = urlComponents?.url else { throw CommentRepositoryError.invalidURL }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // APIリクエストを実行
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw CommentRepositoryError.networkError(error)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw CommentRepositoryError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw CommentRepositoryError.serverError("Status: \(httpResponse.statusCode), Message: \(errorMessage)")
        }
        
        // レスポンスをデコード
        let decoder = JSONDecoder()
        do {
            let apiResponse = try decoder.decode(CommentGETResponse.self, from: data)
            return apiResponse
        } catch {
            throw CommentRepositoryError.decodingError("Failed to decode response: \(error.localizedDescription)" as! Error)
        }
    }
}

// コメント投稿のボティ
struct CommentPOSTBody: Codable {
    var user_id: String
    var post_id: Int
    var content: String
}

// 投稿した時のレスポンス
struct CommentPOSTResponse: Codable {
    var data: data
    var message: String
    
    struct data: Codable {
        var id: Int
        var user_id: String
        var post_id: Int
        var content: String
    }
}

// コメント取得のレスポンス
struct CommentGETResponse: Codable {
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
enum CommentRepositoryError: Error {
    case invalidURL
    case failedGetUserId
    case networkError(Error)
    case invalidResponse
    case serverError(String)
    case decodingError(Error)
}

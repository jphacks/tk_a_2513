import Foundation
import Combine
import UIKit

@MainActor
class TimelineViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    var page = 1
    let limit = 10
    
    private let currentUser = {
        let id = UserDefaults.standard.string(forKey: UserDefaultsKey.userID) ?? ""
        let name = UserDefaults.standard.string(forKey: UserDefaultsKey.userName) ?? ""
        return User(id: id, name: name)
    }
    
    init() {
        Task {
            posts = []
            await fetchData()
        }
    }
    
    // リアクションを切り替え
    func toggleReaction(for post: Post) {
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        var updatedPost = posts[index]
        
        // TODO: 自分がいいねしているかで取り消すかどうかを出し分ける
        let alreadyLiked = true
        if alreadyLiked {
            updatedPost.likeCount -= 1
        } else {
            updatedPost.likeCount += 1
        }
        
        posts[index] = updatedPost
    }
    
    // 投稿を追加
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
    }
    
    // コメントを追加
    func addComment(_ text: String, to post: Post) {
//        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
//        
//        let newComment = Comment(
//            userId: currentUser.id,
//            userName: currentUser.name,
//            userAvatar: currentUser.avatar,
//            text: text
//        )
//        
//        posts[index].comments.append(newComment)
    }
    
    private func fetchData() async {
        let repository = PostRepository.shared
        let userRepository = UserRepository.shared
        do {
            let response = try await repository.fetchPosts(userId: currentUser().id, page: page, limit: limit)
            for data in response.data.posts {
                let userData = try await userRepository.fetchUser(userId: data.user_id)
                let data = Post(id: data.id, userId: data.user_id, userName: userData.user.name, userAvatar: userData.user.profileUrl.convertBase64ToImage(), content: data.content, imageData: data.image_url.convertBase64ToImage(), likeCount: data.like, commentCount: data.comment)
                posts.append(data)
            }
        } catch {
            print("❌ fetch post error: \(error)")
        }
        
    }
}

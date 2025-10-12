import Foundation
import Combine

@MainActor
class CommentViewModel: ObservableObject {
    @Published var commentText: String = ""
    @Published var post: Post
    @Published var comments: [Comment] = []
    var page: Int = 1
    let limit: Int = 10
    
    private var timelineViewModel: TimelineViewModel
    
    init(post: Post, timelineViewModel: TimelineViewModel) {
        self.post = post
        self.timelineViewModel = timelineViewModel
        Task {
            await fetchComments()
        }
    }
    
    var canSubmit: Bool {
        !commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func fetchComments() async {
        do {
            let repository = CommentRepository.shared
            let userRepository = UserRepository.shared
            let response = try await repository.getComment(post_id: post.id, page: page, limit: limit)
            for data in response.data.comments {
                let userName = try await userRepository.fetchUser(userId: data.user_id).user.name
                let comment = Comment(userName: userName, text: data.content)
                comments.append(comment)
            }
        } catch {
            print("❌ fetch comments error: \(error)")
        }
    }
    
    func submitComment() {
        guard canSubmit else { return }
        
        timelineViewModel.addComment(commentText, to: post)
        
        // UIを更新するために投稿を再取得
        if let updatedPost = timelineViewModel.posts.first(where: { $0.id == post.id }) {
            post = updatedPost
        }
        
        commentText = ""
    }
}

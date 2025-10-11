import Foundation
import Combine

@MainActor
class CommentViewModel: ObservableObject {
    @Published var commentText: String = ""
    @Published var post: Post
    
    private let timelineViewModel: TimelineViewModel
    
    init(post: Post, timelineViewModel: TimelineViewModel) {
        self.post = post
        self.timelineViewModel = timelineViewModel
    }
    
    var canSubmit: Bool {
        !commentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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

import Foundation
import Combine
import UIKit

@MainActor
class TimelineViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let currentUser = User(name: "あなた", avatar: UIImage(systemName: "person.fill"))
    
    init() {
        loadMockData()
    }
    
    // リアクションを切り替え
    func toggleReaction(_ type: ReactionType, for post: Post) {
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        var updatedPost = posts[index]
        
        if updatedPost.userReaction == type {
            // 取り消し
            switch type {
            case .like: updatedPost.reactions.like -= 1
            case .clap: updatedPost.reactions.clap -= 1
            case .flower: updatedPost.reactions.flower -= 1
            }
            updatedPost.userReaction = nil
        } else {
            // 前のリアクションを取り消し
            if let prevReaction = updatedPost.userReaction {
                switch prevReaction {
                case .like: updatedPost.reactions.like -= 1
                case .clap: updatedPost.reactions.clap -= 1
                case .flower: updatedPost.reactions.flower -= 1
                }
            }
            // 新しいリアクションを追加
            switch type {
            case .like: updatedPost.reactions.like += 1
            case .clap: updatedPost.reactions.clap += 1
            case .flower: updatedPost.reactions.flower += 1
            }
            updatedPost.userReaction = type
        }
        
        posts[index] = updatedPost
    }
    
    // 投稿を追加
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
    }
    
    // コメントを追加
    func addComment(_ text: String, to post: Post) {
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        let newComment = Comment(
            userId: currentUser.id,
            userName: currentUser.name,
            userAvatar: currentUser.avatar,
            text: text
        )
        
        posts[index].comments.append(newComment)
    }
    
    // モックデータ読み込み
    private func loadMockData() {
        let calendar = Calendar.current
        let now = Date()
        
        posts = [
            Post(
                userName: "田中さん",
                userAvatar: UIImage(systemName: "person.fill"),
                content: "今日は朝から公園を散歩してきました。桜がきれいに咲いていて気持ちよかったです。",
                timestamp: calendar.date(byAdding: .hour, value: -2, to: now)!,
                distance: "250m",
                reactions: Reactions(like: 5, clap: 2, flower: 3),
                comments: [
                    Comment(
                        userName: "山田さん",
                        userAvatar: UIImage(systemName: "person.fill"),
                        text: "いいですね！私も行ってみます",
                        timestamp: calendar.date(byAdding: .hour, value: -1, to: now)!
                    ),
                    Comment(
                        userName: "伊藤さん",
                        userAvatar: UIImage(systemName: "person.fill"),
                        text: "桜きれいでしたね",
                        timestamp: calendar.date(byAdding: .minute, value: -30, to: now)!
                    )
                ]
            ),
            Post(
                userName: "佐藤さん",
                userAvatar: UIImage(systemName: "person.fill"),
                content: "",
                emoji: "🌸",
                timestamp: calendar.date(byAdding: .hour, value: -4, to: now)!,
                distance: "480m",
                reactions: Reactions(like: 8, clap: 1, flower: 6),
                userReaction: .flower,
                comments: [
                    Comment(
                        userName: "高橋さん",
                        userAvatar: UIImage(systemName: "person.fill"),
                        text: "きれいな桜ですね！",
                        timestamp: calendar.date(byAdding: .hour, value: -3, to: now)!
                    )
                ]
            ),
            Post(
                userName: "鈴木さん",
                userAvatar: UIImage(systemName: "person.fill"),
                content: "スーパーで美味しそうなお魚が安く売っていました。今夜は煮付けにします。",
                timestamp: calendar.date(byAdding: .hour, value: -6, to: now)!,
                distance: "720m",
                reactions: Reactions(like: 3, clap: 4, flower: 1),
                userReaction: .like
            )
        ]
    }
}

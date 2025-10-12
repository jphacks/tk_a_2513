import SwiftUI

struct TimelineView: View {
    // 起動回数: 3回目までチュートリアル表示（不要なら丸ごと削除OK）
    @AppStorage("launchCount") private var launchCount = 0
    @State private var showTutorial = false
    
    // 既存の状態（例）
    @StateObject private var viewModel = TimelineViewModel()
    @State private var showPostCreation = false
    @State private var selectedPost: Post?
    @State private var showComments = false
    
    var body: some View {
        ZStack {
            // ---- あなたの既存UI ----
            Color.black.ignoresSafeArea()
            
            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.posts, id: \.id) { post in
                        PostCardView(
                            post: post,
                            onReaction: { type in
                                viewModel.toggleReaction(type, for: post)
                            },
                            onCommentTap: {
                                selectedPost = post
                                showComments = true
                            }
                        )
                        .frame(height: UIScreen.main.bounds.height)
                        .containerRelativeFrame([.horizontal, .vertical])
                        .clipped()
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.paging)
            .ignoresSafeArea()
            
            // 投稿ボタン
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { showPostCreation = true }) {
                        ZStack {
                            LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(width: 70, height: 70)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                            Text("+")
                                .font(.system(size: 50, weight: .light))
                                .foregroundColor(.white)
                                .offset(y: -2)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 10)
                }
            }
        }
        // ✅ 表示トリガは task の方が安定（初回描画後に走る）
        .task {
            // 3回目まで表示（不要ならこの if を外して `showTutorial = true` だけに）
            launchCount += 1
            if launchCount <= 3 {
                // 初回フレーム後のメインスレッドでフラグON
                await MainActor.run { showTutorial = true }
            }
        }
        // ✅ .sheet でチュートリアル表示（他の fullScreenCover と競合しにくい）
        .sheet(isPresented: $showTutorial) {
            TutorialView() // ← 5枚画像のビュー。未作成なら前回の TutorialView を使ってください
                .interactiveDismissDisabled(true) // スワイプで閉じて欲しくない場合は有効化
                .presentationDetents([.large])     // 全画面にしたいなら .presentationCornerRadius など調整
        }
        // 既存のモーダル（この2つと同時に出さなければOK）
        .fullScreenCover(isPresented: $showPostCreation) {
            PostCreationView(timelineViewModel: viewModel)
        }
        .fullScreenCover(isPresented: $showComments) {
            if let post = selectedPost {
                CommentView(post: post, timelineViewModel: viewModel)
            }
        }
    }
}


#Preview {
    TimelineView()
}

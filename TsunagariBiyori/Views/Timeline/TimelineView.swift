import SwiftUI

struct TimelineView: View {
    @StateObject private var viewModel = TimelineViewModel()
    @State private var showPostCreation = false
    @State private var selectedPost: Post?
    @State private var showComments = false
    
    var body: some View {
        ZStack {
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
                                DispatchQueue.main.async {
                                    selectedPost = post
                                }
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
                            LinearGradient(
                                colors: [.pink, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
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

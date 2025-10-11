import SwiftUI

struct CommentView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: CommentViewModel
    
    init(post: Post, timelineViewModel: TimelineViewModel) {
        _viewModel = StateObject(wrappedValue: CommentViewModel(post: post, timelineViewModel: timelineViewModel))
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.1, green: 0.1, blue: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ヘッダー
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    Text("コメント \(viewModel.post.comments.count)件")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(Color(red: 0.1, green: 0.1, blue: 0.1))
                
                Divider().background(Color.gray.opacity(0.3))
                
                // コメント一覧
                ScrollView {
                    if viewModel.post.comments.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            Text("💬")
                                .font(.system(size: 80))
                            Text("まだコメントがありません")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .frame(height: 400)
                    } else {
                        VStack(spacing: 16) {
                            ForEach(viewModel.post.comments) { comment in
                                CommentRowView(comment: comment)
                            }
                        }
                        .padding(24)
                    }
                }
                
                // 入力欄
                HStack(spacing: 12) {
                    TextField("", text: $viewModel.commentText, prompt: Text("コメントを入力...").foregroundColor(.gray))
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .background(Color(white: 0.15))
                        .cornerRadius(28)
                    
                    Button(action: { viewModel.submitComment() }) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 64)
                            .background(viewModel.canSubmit ? Color.blue : Color.gray)
                            .clipShape(Circle())
                    }
                    .disabled(!viewModel.canSubmit)
                }
                .padding(24)
                .background(Color(red: 0.1, green: 0.1, blue: 0.1))
            }
        }
    }
}

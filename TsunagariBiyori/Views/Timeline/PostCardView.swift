import SwiftUI

struct PostCardView: View {
    let post: Post
    let onReaction: (ReactionType) -> Void
    let onCommentTap: () -> Void
    
    @State private var yOffsets: [CGFloat] = [0, 0, 0]
    
    var body: some View {
        ZStack {
            // MARK: - 背景エフェクト（画像 or 絵文字）
            if let data = post.imageData,
               let uiImage = UIImage(data: data) {
                // 写真背景（ぼかし＋薄く）
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 400)
                    .blur(radius: 80)
                    .opacity(0.25)
                    .ignoresSafeArea()
//                    .padding(.horizontal, 20)
            } else if let emoji = post.emoji {
                // 絵文字背景
                Text(emoji)
                    .font(.system(size: 300))
                    .blur(radius: 100)
                    .opacity(0.2)
            }
            
            VStack(spacing: 0) {
                // ユーザー情報
                HStack {
                    if let avatarImage = post.userAvatar {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 50, height: 50)
                            .foregroundColor(.white)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(post.userName)
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(radius: 5)
                        
                        HStack(spacing: 12) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 20))
                            Text(post.distance)
                                .font(.system(size: 20))
                            Text(post.relativeTime)
                                .font(.system(size: 20))
                        }
                        .foregroundColor(.white)
                        .shadow(radius: 5)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                Spacer()
                
                // コンテンツ
                VStack(spacing: 24) {
                    if let data = post.imageData,
                       let uiImage = UIImage(data: data) {
                        // 投稿画像を中央に表示
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .cornerRadius(20)
                            .shadow(radius: 10)
                            .padding(.horizontal, 40)
                    } else if let emoji = post.emoji {
                        // 絵文字投稿
                        Text(emoji)
                            .font(.system(size: 150))
                    }
                    
                    if !post.content.isEmpty {
                        Text(post.content)
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(8)
                            .shadow(radius: 5)
                            .padding(.horizontal, 24)
                    }
                }
                
                Spacer()
            }
            
            // アクションボタン
            VStack(spacing: 24) {
                Spacer()
                
                ReactionButton(
                    icon: "heart.fill",
                    count: post.reactions.like,
                    isActive: post.userReaction == .like,
                    activeColor: .red
                ) {
                    if post.userReaction != .like {
                        SoundPlayer.playSound(named: "likeSound")
                    }
                    onReaction(.like)
                }
                
                ReactionButton(
                    icon: "sparkles",
                    count: post.reactions.clap,
                    isActive: post.userReaction == .clap,
                    activeColor: .yellow
                ) {
                    if post.userReaction != .clap {
                        SoundPlayer.playSound(named: "sparkSound")
                    }
                    onReaction(.clap)
                }
                
                ReactionButton(
                    icon: "leaf.fill",
                    count: post.reactions.flower,
                    isActive: post.userReaction == .flower,
                    activeColor: .pink
                ) {
                    if post.userReaction != .flower{
                        SoundPlayer.playSound(named: "amazedSound")
                    }
                    onReaction(.flower)
                }
                
                ReactionButton(
                    icon: "message.fill",
                    count: post.comments.count,
                    isActive: false,
                    activeColor: .blue
                ) {
                    onCommentTap()
                }
            }
            .padding(.trailing, 16)
            .padding(.bottom, 140)
            .frame(maxWidth: .infinity, alignment: .trailing)
            
            HStack {
                ForEach(0..<3, id: \.self) { index in
                    VStack {
                        ZStack {
                            Circle()
                                .fill(.black.opacity(0.5))
                                .frame(width: 60, height: 60)
                            Circle()
                                .fill(.white)
                                .frame(width: 50, height: 50)
                        }
                        .shadow(radius: 1.0)
                        Text("xxx")
                            .font(.caption2)
                            .foregroundStyle(.white)

                    }
                    .offset(x: -CGFloat(index * 20))
                    .offset(y: yOffsets[index])
                    .animation(.easeInOut(duration: 2)
                        .repeatForever(autoreverses: true)
                        .delay(Double.random(in: 0...1)), value: yOffsets[index])
                }
                .offset(x: 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding()
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
                for i in 0..<3 {
                    withAnimation {
                        yOffsets[i] = CGFloat.random(in: -10...10)
                    }
                }
            }
        }
    }
}

#Preview {
   PostCardView(post: Post(userName: "ショーン", userAvatar: "", content: "test", distance: "100")) { ReactionType in
    } onCommentTap: {
    }
    .background(Color.black)
}

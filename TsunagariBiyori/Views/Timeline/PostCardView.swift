import SwiftUI

struct PostCardView: View {
    let post: Post
    let onReaction: (ReactionType) -> Void
    let onCommentTap: () -> Void
    
    var body: some View {
        ZStack {
            // 背景エフェクト
            if let image = post.image {
                Text(image)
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
                    if let image = post.image {
                        Text(image)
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
        }
    }
}

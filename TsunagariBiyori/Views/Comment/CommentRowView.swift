import SwiftUI

struct CommentRowView: View {
    let comment: Comment
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let avatarImage = comment.userAvatar {
                Image(uiImage: avatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 40, height: 40)
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Text(comment.userName)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(comment.relativeTime)
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
                
                Text(comment.text)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(20)
    }
}

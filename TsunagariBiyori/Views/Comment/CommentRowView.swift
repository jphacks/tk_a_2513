import SwiftUI

struct CommentRowView: View {
    let comment: Comment
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(comment.userAvatar)
                .font(.system(size: 40))
            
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

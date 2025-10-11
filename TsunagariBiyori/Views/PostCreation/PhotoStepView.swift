import SwiftUI

struct PhotoStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("写真やスタンプを\n追加しますか？")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .lineSpacing(8)
            
            Text("なくても投稿できます。お好みでどうぞ")
                .font(.system(size: 22))
                .foregroundColor(.gray)
                .lineSpacing(6)
            
            // スタンプ選択
            VStack(alignment: .leading, spacing: 16) {
                Text("スタンプを選ぶ")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(viewModel.emojis, id: \.self) { emoji in
                        Button(action: {
                            viewModel.toggleEmoji(emoji)
                        }) {
                            Text(emoji)
                                .font(.system(size: 60))
                                .frame(width: 80, height: 80)
                                .background(
                                    viewModel.selectedEmoji == emoji ?
                                    Color.blue.opacity(0.3) : Color(white: 0.15)
                                )
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(
                                            viewModel.selectedEmoji == emoji ? Color.blue : Color.clear,
                                            lineWidth: 3
                                        )
                                )
                        }
                    }
                }
            }
            .padding(.top, 20)
        }
    }
}

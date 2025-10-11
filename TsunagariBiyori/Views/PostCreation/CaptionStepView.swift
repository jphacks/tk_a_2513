import SwiftUI

struct CaptionStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("今日の出来事を\n書いてみましょう")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .lineSpacing(8)
            
            Text("ご近所の方に向けて、今日のできごとや気持ちを自由に書いてください")
                .font(.system(size: 22))
                .foregroundColor(.gray)
                .lineSpacing(6)
            
            TextEditor(text: $viewModel.caption)
                .font(.system(size: 26))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .background(Color(white: 0.15))
                .cornerRadius(16)
                .frame(height: 220)
                .padding(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                )
            
            if viewModel.caption.isEmpty {
                Text("例: 今日は天気が良かったので、公園を散歩しました")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
                    .italic()
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 60)
    }
}

#Preview {
    let dummyViewModel = PostCreationViewModel()
    dummyViewModel.caption = ""
    return CaptionStepView(viewModel: dummyViewModel)
        .background(Color.black)
}

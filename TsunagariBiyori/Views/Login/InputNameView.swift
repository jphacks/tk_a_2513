import SwiftUI

struct InputNameView: View {
    @ObservedObject var viewModel: LoginViewModel

    // メインカラー #ff5757
    private let mainRed = Color(red: 1.0, green: 0.34, blue: 0.34)

    var body: some View {
        ZStack {
            // 背景色（生成り風）
            Color(red: 0.99, green: 0.97, blue: 0.93)
                .ignoresSafeArea()

            VStack(spacing: 40) {
                // タイトル
                VStack(spacing: 8) {
                    Text("お名前を")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(red: 0.38, green: 0.20, blue: 0.12))
                    Text("入力してください")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(Color(red: 0.38, green: 0.20, blue: 0.12))
                }

                VStack(spacing: 8) {
                    // 入力欄
                    TextField("例）ほのちゃん", text: $viewModel.userName)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 20))
                        .padding(.vertical, 15)
                        .frame(maxWidth: 300)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(mainRed, lineWidth: 2)
                        )
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.2))
                        )
                        .padding(.bottom, 10)

                    // 注意書き（本名NG）
                    Text("※ プライバシーのため\n本名は入力しないでください")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300)
                }

                // 次へボタン
                Button(action: {
                    viewModel.nextPage()
                }) {
                    Text("次へ")
                        .font(.system(size: 22, weight: .bold))
                        .frame(maxWidth: 300)
                        .padding(.vertical, 14)
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(mainRed)
                        )
                }
                .disabled(!viewModel.isValidNext)
                .opacity(viewModel.isValidNext ? 1.0 : 0.5)
            }
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    InputNameView(viewModel: LoginViewModel())
}

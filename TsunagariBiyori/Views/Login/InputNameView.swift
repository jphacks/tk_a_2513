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
                    Text("お名前を\n入力してください")
                        .font(.honoka(size: 48))
                        .foregroundColor(Color(red: 0.38, green: 0.20, blue: 0.12))
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 8) {
                    // 入力欄
                    TextField("例）ほのちゃん", text: $viewModel.userName)
                        .multilineTextAlignment(.center)
                        .font(.honoka(size: 24))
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
                        .font(.honoka(size: 24))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300)
                }

                // 次へボタン
                Button(action: {
                    viewModel.nextPage()
                }) {
                    Text("次へ")
                        .font(.honoka(size: 36))
                        .frame(maxWidth: 300)
                        .padding(.vertical, 14)
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.accent)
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

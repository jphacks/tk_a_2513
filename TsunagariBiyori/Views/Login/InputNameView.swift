import SwiftUI

struct InputNameView: View {
    @ObservedObject var viewModel: LoginViewModel

    var body: some View {
        VStack {
            TextField("名前を入力してください", text: $viewModel.userName)
                .textFieldStyle(.roundedBorder)
                .padding()
            Button("次へ") {
                viewModel.nextPage()
            }
            .disabled(!viewModel.isValidNext)
            .opacity(viewModel.isValidNext ? 1.0 : 0.5)
        }
    }
}

#Preview {
    InputNameView(viewModel: LoginViewModel())
}

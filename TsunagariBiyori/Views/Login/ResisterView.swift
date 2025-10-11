import SwiftUI

struct ResisterView: View {
    @ObservedObject var viewModel: LoginViewModel

    var body: some View {
        VStack {
            Text("登録中...")
            ProgressView()
        }
        .onAppear {
            Task {
                await viewModel.resisterUser()
            }
        }
    }
}

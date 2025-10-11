import SwiftUI

struct StartView: View {
    @StateObject var viewModel: LoginViewModel
    var body: some View {
        VStack {
            Text("つながり日和")
            Text("必ず自宅でこの先の操作を行ってください。")
            Button("始める") {
                viewModel.nextPage()
            }
        }
    }
}

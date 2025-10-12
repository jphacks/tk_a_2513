import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()

    var body: some View {
        Group {
            if viewModel.isRegistrationComplete {
                TimelineView()
            } else {
                VStack {
                    switch viewModel.showPage {
                    case .start:
                        StartView(viewModel: viewModel)
                    case .inputName:
                        InputNameView(viewModel: viewModel)
                    case .takeIcon:
                        TakeIconView(viewModel: viewModel)
                    case .getLocation:
                        GetLocationView(viewModel: viewModel)
                    case .resister:
                        ResisterView(viewModel: viewModel)
                    }
                }
            }
        }
    }
}

#Preview {
    LoginView()
}

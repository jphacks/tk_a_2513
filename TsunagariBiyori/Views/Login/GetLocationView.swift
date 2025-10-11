import SwiftUI

struct GetLocationView: View {
    @ObservedObject var viewModel: LoginViewModel

    var body: some View {
        VStack(spacing: 20) {
            if viewModel.locationPermissionDenied {
                VStack(spacing: 10) {
                    Text("位置情報へのアクセスが必要です")
                        .font(.headline)
                    Text("設定から位置情報へのアクセスを許可してください")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                }
                .padding()
            } else if viewModel.isLoadingLocation {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("位置情報を取得中...")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            } else if let latitude = viewModel.latitude,
                      let longitude = viewModel.longitude {
                VStack(spacing: 10) {
                    Text("位置情報を取得しました")
                        .font(.headline)
                        .onAppear {
                            viewModel.nextPage()
                        }
                }
                .padding()
            }
        }
        .onAppear {
            viewModel.requestLocation()
        }
    }
}

#Preview {
    GetLocationView(viewModel: LoginViewModel())
}

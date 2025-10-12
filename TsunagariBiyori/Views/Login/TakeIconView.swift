import SwiftUI
import AVFoundation

struct TakeIconView: View {
    @ObservedObject var viewModel: LoginViewModel
    @StateObject private var cameraViewModel = CameraViewModel()

    var body: some View {
        ZStack {
            CameraPreview(camera: cameraViewModel)
                .edgesIgnoringSafeArea(.all)

            VStack {
                Spacer()

                if let capturedImage = viewModel.iconImage {
                    Image(uiImage: capturedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        .padding(.bottom, 20)
                }

                Button(action: {
                    cameraViewModel.capturePhoto()
                }) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 70, height: 70)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 3)
                                .frame(width: 80, height: 80)
                        )
                }
                .padding(.bottom, 50)
            }

            if !cameraViewModel.permissionGranted {
                VStack {
                    Text("カメラへのアクセスが必要です")
                        .foregroundColor(.white)
                        .padding()
                    Text("設定からカメラへのアクセスを許可してください")
                        .font(.caption)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .background(Color.black.opacity(0.7))
                .cornerRadius(10)
            }
        }
        .onAppear {
            cameraViewModel.checkPermissions()
            cameraViewModel.onImageCaptured = { image in
                viewModel.capturePhoto(image: image)
                // 2秒後に次の画面に遷移
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    viewModel.nextPage()
                }
            }
        }
    }
}

// MARK: - Camera Preview
struct CameraPreview: UIViewRepresentable {
    @ObservedObject var camera: CameraViewModel

    func makeUIView(context: Context) -> UIView {
        let view = PreviewView()
        view.backgroundColor = .black
        camera.previewView = view
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewView = uiView as? PreviewView {
            camera.updatePreviewLayerFrame(previewView.bounds)
        }
    }
}

// MARK: - Preview View
class PreviewView: UIView {
    override func layoutSubviews() {
        super.layoutSubviews()
        // サブレイヤーのフレームを更新
        layer.sublayers?.forEach { sublayer in
            if sublayer is AVCaptureVideoPreviewLayer {
                sublayer.frame = bounds
            }
        }
    }
}

#Preview {
    TakeIconView(viewModel: LoginViewModel())
}

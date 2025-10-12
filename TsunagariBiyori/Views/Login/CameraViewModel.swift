import AVFoundation
import SwiftUI
import Combine

class CameraViewModel: NSObject, ObservableObject {
    @Published var capturedImage: UIImage?
    @Published var permissionGranted = false

    var onImageCaptured: ((UIImage) -> Void)?

    var previewView: UIView? {
        didSet {
            if previewView != nil {
                setupPreviewLayer()
            }
        }
    }

    private var previewLayer: AVCaptureVideoPreviewLayer?
    private let cameraPosition: AVCaptureDevice.Position = .front
    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()

    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionGranted = true
            setupCaptureSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                    if granted {
                        self?.setupCaptureSession()
                    }
                }
            }
        default:
            permissionGranted = false
        }
    }

    private func setupCaptureSession() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            self.session.beginConfiguration()

            self.session.inputs.forEach { self.session.removeInput($0) }

            guard let device = AVCaptureDevice.DiscoverySession(
                deviceTypes: [.builtInWideAngleCamera],
                mediaType: .video,
                position: .unspecified
            ).devices.first(where: { $0.position == self.cameraPosition }),
                  let input = try? AVCaptureDeviceInput(device: device) else {
                self.session.commitConfiguration()
                return
            }

            if self.session.canAddInput(input) {
                self.session.addInput(input)
            }

            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }

            self.session.commitConfiguration()
            self.session.startRunning()

            DispatchQueue.main.async {
                self.setupPreviewLayer()
            }
        }
    }

    private func setupPreviewLayer() {
        guard let previewView = previewView else { return }

        if previewLayer == nil {
            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspectFill
            previewView.layer.insertSublayer(previewLayer, at: 0)
            self.previewLayer = previewLayer
        }

        // フレームを更新
        previewLayer?.frame = previewView.bounds
    }

    func updatePreviewLayerFrame(_ bounds: CGRect) {
        guard bounds != .zero else { return }
        DispatchQueue.main.async { [weak self] in
            self?.previewLayer?.frame = bounds
        }
    }

    func capturePhoto() {
        let photoSettings = AVCapturePhotoSettings()
        if let photoOutputConnection = photoOutput.connection(with: .video) {
            photoOutputConnection.videoOrientation = currentVideoOrientation()
        }
        photoOutput.capturePhoto(with: photoSettings, delegate: self)
    }

    private func currentVideoOrientation() -> AVCaptureVideoOrientation {
        guard let interfaceOrientation = UIApplication.shared.windows
            .first(where: { $0.isKeyWindow })?
            .windowScene?
            .interfaceOrientation else {
            return .portrait
        }

        switch interfaceOrientation {
        case .portrait:
            return .portrait
        case .portraitUpsideDown:
            return .portraitUpsideDown
        case .landscapeLeft:
            return .landscapeLeft
        case .landscapeRight:
            return .landscapeRight
        default:
            return .portrait
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil,
              let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            return
        }

        DispatchQueue.main.async {
            self.capturedImage = image
            self.onImageCaptured?(image)
        }
    }
}

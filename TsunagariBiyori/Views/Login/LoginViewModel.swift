import Foundation
import Combine
import SwiftUI
import AVFoundation
import CoreLocation

@MainActor
class LoginViewModel: NSObject, ObservableObject {
    @Published var showPage: LoginPage = .start
    @Published var userName: String = "" {
        didSet {
            validateInputName()
        }
    }
    @Published var iconImage: UIImage?
    @Published var isValidNext: Bool = false
    @Published var latitude: Double?
    @Published var longitude: Double?
    @Published var locationPermissionDenied = false
    @Published var isLoadingLocation = false
    @Published var isRegistrationComplete = false

    private var countdownTimer: Timer?
    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    private func validateInputName() {
        isValidNext = !userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func nextPage() {
        if showPage == .resister {
            return
        }
        if let nextPage = LoginPage(rawValue: showPage.rawValue + 1) {
            showPage = nextPage
        }
    }

    func capturePhoto(image: UIImage) {
        iconImage = image
    }

    func requestLocation() {
        isLoadingLocation = true

        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            locationPermissionDenied = true
            isLoadingLocation = false
        @unknown default:
            locationPermissionDenied = true
            isLoadingLocation = false
        }
    }
    
    func resisterUser() async {
        let repository = UserRepository.shared
        guard let latitude, let longitude else { return }
        do {
            let response = try await repository.createUser(
                name: userName,
                profileUrl: iconImage?.convertImageToBase64() ?? "",
                latitude: latitude,
                longitude: longitude
            )
            UserDefaults.standard.set(response.user.uid, forKey: UserDefaultsKey.userID)
            UserDefaults.standard.set(response.user.profileUrl, forKey: UserDefaultsKey.profileURL)
            UserDefaults.standard.set(response.user.latitude, forKey: UserDefaultsKey.latitude)
            UserDefaults.standard.set(response.user.longitude, forKey: UserDefaultsKey.longitude)
            UserDefaults.standard.set(response.user.name, forKey: UserDefaultsKey.userName)
            dump(response)

            // UserDefaults保存完了後、登録完了フラグを立てる
            print("✅ Registration completed, navigating to Timeline")
            isRegistrationComplete = true

        } catch {
            print("❌ Registration error: \(error)")
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension LoginViewModel: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                manager.requestLocation()
            case .denied, .restricted:
                locationPermissionDenied = true
                isLoadingLocation = false
            case .notDetermined:
                break
            @unknown default:
                locationPermissionDenied = true
                isLoadingLocation = false
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        Task { @MainActor in
            self.latitude = location.coordinate.latitude
            self.longitude = location.coordinate.longitude
            self.isLoadingLocation = false
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
        Task { @MainActor in
            self.isLoadingLocation = false
            self.locationPermissionDenied = true
        }
    }
}

public enum LoginPage: Int {
    case start = 0
    case inputName = 1
    case takeIcon = 2
    case getLocation = 3
    case resister = 4
}

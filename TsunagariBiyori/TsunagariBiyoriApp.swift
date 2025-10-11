import SwiftUI

@main
struct TsunagariBiyoriApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.font, .custom("honoka-maru-gothic", size: 16))
        }
    }
}

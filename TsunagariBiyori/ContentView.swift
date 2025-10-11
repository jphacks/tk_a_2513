import SwiftUI

struct ContentView: View {
    var body: some View {
        if UserDefaults.standard.string(forKey: "userID") == nil {
            LoginView()
        } else {
            TimelineView()
        }
    }
}

#Preview {
    ContentView()
}

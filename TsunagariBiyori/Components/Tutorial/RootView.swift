import SwiftUI

struct RootView: View {
    @AppStorage("launchCount") private var launchCount = 0
    @State private var showTutorial = false
    
    var body: some View {
        ZStack {
            // あなたのメインUI
            Color.black.ignoresSafeArea()
            Text("メイン画面")
                .foregroundColor(.white)
        }
        .onAppear {
            launchCount += 1
            if launchCount <= 3 {
                showTutorial = true
            }
        }
        .fullScreenCover(isPresented: $showTutorial) {
            TutorialView()
        }
    }
}

#Preview {
    RootView()
}

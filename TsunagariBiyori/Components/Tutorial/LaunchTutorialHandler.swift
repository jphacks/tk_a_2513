// LaunchTutorialHandler.swift
import SwiftUI

// あなたのメイン画面の仮View
struct MainContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("メイン画面")
                .font(.largeTitle.bold())
            Text("アプリ起動回数によってチュートリアルが制御されます。")
                .foregroundColor(.secondary)
        }
    }
}

// ImagePagerExample.swift
import SwiftUI

struct ImageSlideView: View {
    let name: String
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image(name)
                .resizable()
                .scaledToFit()
                .padding(24)
        }
    }
}

// TutorialView.swift
//import SwiftUI
//
//struct TutorialView: View {
//    @Environment(\.dismiss) private var dismiss
//    private let pages: [AnyView] = [
//        AnyView(GIFImage(name: "tutorial_step1")),   // tutorial_step1.gif
//        AnyView(GIFImage(name: "tutorial_step2")),   // tutorial_step2.gif
//        AnyView(ImageSlideView(name: "slide3")),     // 普通の静止画もOK
//        AnyView(GIFImage(name: "tutorial_step4")),   // tutorial_step4.gif
//        AnyView(ImageSlideView(name: "slide5"))
//    ]
//    
//    var body: some View {
//        ZStack {
//            Color.black.ignoresSafeArea()
//            PageView(pages)
//                .overlay(alignment: .topTrailing) {
//                    Button("スキップ") { dismiss() }
//                        .font(.callout.weight(.semibold))
//                        .padding(.horizontal, 16)
//                        .padding(.top, 12)
//                        .tint(.white.opacity(0.95))
//                }
//                .overlay(alignment: .bottom) {
//                    Button {
//                        dismiss()
//                    } label: {
//                        Text("はじめる")
//                            .font(.headline)
//                            .padding(.horizontal, 28)
//                            .padding(.vertical, 12)
//                            .background(.white, in: Capsule())
//                    }
//                    .padding(.bottom, 36)
//                }
//        }
//        .preferredColorScheme(.dark)
//    }
//}
//
//struct ImageSlideView: View {
//    let name: String
//    var body: some View {
//        ZStack {
//            Color.black.ignoresSafeArea()
//            Image(name)
//                .resizable()
//                .scaledToFit()
//                .padding(24)
//        }
//    }
//}

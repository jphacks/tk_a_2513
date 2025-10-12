import SwiftUI

struct ConfirmStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("投稿内容を確認してください")
                .font(.honoka(size: 32))
                .foregroundColor(.brown)
                .lineSpacing(8)
            
            VStack(spacing: 0) {
//                HStack {
//                    Text("👤")
//                        .font(.system(size: 30))
//
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("あなた")
//                            .font(.honoka(size: 30))
//                            .foregroundColor(.background)
                        
//                        HStack(spacing: 12) {
//                            Image(systemName: "mappin.circle.fill")
//                                .font(.system(size: 20))
//                            Text("現在地")
//                                .font(.honoka(size: 20))
//                            Text("たった今")
//                                .font(.honoka(size: 20))
//                        }
//                        .foregroundColor(.background)
//                    }
//                    Spacer()
//                }
//                .padding(24)
                
                if let uiImage = viewModel.selectedImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 300)
                        .clipped()
                        .overlay(alignment: .topTrailing) {
                            Button {
                                viewModel.clearSelectedImage()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .padding(8)
                            }
                        }
                        .accessibilityLabel("選択した写真のプレビュー")
                        .padding(.bottom, 8)
                } else {
                    // どちらもない場合（仕様に応じて非表示でもOK）
                    HStack(spacing: 8) {
                        Image(systemName: "photo")
                        Text("写真やスタンプはありません（任意）")
                    }
                    .font(.honoka(size: 18))
                    .foregroundColor(.brown.opacity(0.7))
                    .padding(.vertical, 24)
                }
                
                if !viewModel.caption.isEmpty {
                    Text(viewModel.caption)
                        .font(.honoka(size: 26))
                        .foregroundColor(.brown)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                }
            }
            .background(.lightGray)
            .cornerRadius(24)
            
            HStack(spacing: 12) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.accent)
                
                Text("この投稿は現在地から半径1km以内のご近所の方に届きます")
                    .font(.honoka(size: 20))
                    .foregroundColor(.brown.opacity(0.7))
                    .lineSpacing(4)
            }
            .padding(20)
            .background(Color.accent.opacity(0.1))
            .cornerRadius(16)
        }
    }
}

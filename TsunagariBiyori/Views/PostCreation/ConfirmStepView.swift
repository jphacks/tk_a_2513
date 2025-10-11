import SwiftUI

struct ConfirmStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("投稿内容を\n確認してください")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .lineSpacing(8)
            
            // プレビュー
            VStack(spacing: 0) {
                HStack {
                    Text("👤")
                        .font(.system(size: 50))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("あなた")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 12) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 20))
                            Text("現在地")
                                .font(.system(size: 20))
                            Text("たった今")
                                .font(.system(size: 20))
                        }
                        .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                }
                .padding(24)
                
                if !viewModel.selectedEmoji.isEmpty {
                    Text(viewModel.selectedEmoji)
                        .font(.system(size: 120))
                        .padding(.vertical, 24)
                }
                
                if !viewModel.caption.isEmpty {
                    Text(viewModel.caption)
                        .font(.system(size: 26))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                }
            }
            .background(Color(white: 0.15))
            .cornerRadius(24)
            
            HStack(spacing: 12) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)
                
                Text("この投稿は現在地から半径1km以内のご近所の方に届きます")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
                    .lineSpacing(4)
            }
            .padding(20)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(16)
        }
    }
}

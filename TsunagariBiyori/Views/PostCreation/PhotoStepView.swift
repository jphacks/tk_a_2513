import SwiftUI
import PhotosUI

struct PhotoStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("写真やスタンプを\n追加しますか？")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .lineSpacing(8)
            
            Text("なくても投稿できます。お好みでどうぞ")
                .font(.system(size: 22))
                .foregroundColor(.gray)
                .lineSpacing(6)
            
            PhotosPicker (
                selection: $selectedItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                HStack{
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 26))
                    Text("写真を投稿")
                        .font(.system(size: 22, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(14)
                .foregroundColor(.white)
            }
            .onChange(of: selectedItem) { newItem in
                loadTransferable(from: newItem)
            }
            
            // 🖼 選択した写真のプレビュー
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .cornerRadius(14)
                    .clipped()
            }
            
            // スタンプ選択
            VStack(alignment: .leading, spacing: 16) {
                Text("スタンプを選ぶ")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(viewModel.emojis, id: \.self) { emoji in
                        Button(action: {
                            viewModel.toggleEmoji(emoji)
                        }) {
                            Text(emoji)
                                .font(.system(size: 60))
                                .frame(width: 80, height: 80)
                                .background(
                                    viewModel.selectedEmoji == emoji ?
                                    Color.blue.opacity(0.3) : Color(white: 0.15)
                                )
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(
                                            viewModel.selectedEmoji == emoji ? Color.blue : Color.clear,
                                            lineWidth: 3
                                        )
                                )
                        }
                    }
                }
            }
            .padding(.top, 20)
        }
    }
    private func loadTransferable(from item: PhotosPickerItem?) {
        Task {
            if let data = try? await item?.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                await MainActor.run {
                    self.selectedImage = image
                    // 🔁 ViewModel側で画像保持したい場合はここで渡す
                    viewModel.selectedImage = image
                }
            }
        }
    }
}

#Preview {
    TimelineView()
}

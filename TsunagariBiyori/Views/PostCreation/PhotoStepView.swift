import SwiftUI
import PhotosUI

struct PhotoStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 20) {
                Text("写真を追加します")
                    .font(.honoka(size: 32))
                    .foregroundColor(.brown)
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Text("なくても投稿できます。\nお好みで追加しましょう")
                    .font(.honoka(size: 24))
                    .foregroundColor(.brown)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                PhotosPicker (
                    selection: $selectedItem,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    HStack{
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 26))
                        Text("写真を投稿")
                            .font(.honoka(size: 22))
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accent)
                    .cornerRadius(14)
                    .foregroundColor(.background)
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
            }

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

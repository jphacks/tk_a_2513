import Foundation
import Combine
import UIKit

enum PostCreationStep {
    case caption
    case photo
    case confirm
}

@MainActor
class PostCreationViewModel: ObservableObject {
    @Published var currentStep: PostCreationStep = .caption
    @Published var caption: String = ""
    @Published var selectedEmoji: String = ""
    @Published var isValid = false
    @Published var selectedImage: UIImage? = nil   // ← ここに写真を保持
    
    let emojis = ["🌸", "🌻", "🌺", "🍀", "🌈", "☀️", "⭐️", "🎉", "🎊", "🎁", "☕️", "🍰", "🍜", "🐕", "🐈", "🦋"]
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupValidation()
    }
    
    private func setupValidation() {
        $caption
            .map { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .assign(to: &$isValid)
    }
    
    // MARK: - 画像/メディアの有無
    var hasSelectedImage: Bool { selectedImage != nil }
    var hasEmoji: Bool { !selectedEmoji.isEmpty }
    var hasMedia: Bool { hasSelectedImage || hasEmoji }
    
    // 任意：写真を削除
    func clearSelectedImage() {
        selectedImage = nil
    }
    
    // 任意：画像をDataへ（アップロードや保存で使う）
    func selectedImageJPEGData(quality: CGFloat = 0.85) -> Data? {
        guard let img = selectedImage else { return nil }
        return img.jpegData(compressionQuality: quality)
    }
    
    var stepTitle: String {
        switch currentStep {
        case .caption: return "1. 文章を書く"
        case .photo: return "2. 写真・スタンプ"
        case .confirm: return "3. 確認"
        }
    }
    
    var nextButtonText: String {
        switch currentStep {
        case .caption: return "次へ"
        case .photo: return "次へ"
        case .confirm: return "投稿する"
        }
    }
    
    var canProceed: Bool {
        switch currentStep {
        case .caption:
            return isValid
        case .photo:
            return true // 写真/スタンプがなくても投稿可の仕様ならtrue
        case .confirm:
            return true
        }
    }
    
    func goToNextStep() {
        switch currentStep {
        case .caption:
            currentStep = .photo
        case .photo:
            currentStep = .confirm
        case .confirm:
            break
        }
    }
    
    func goToPreviousStep() {
        switch currentStep {
        case .caption:
            break
        case .photo:
            currentStep = .caption
        case .confirm:
            currentStep = .photo
        }
    }
    
    func createPost() -> Post {
        let data = selectedImage?.jpegData(compressionQuality: 0.85)
        return Post(
            userName: "あなた",
            userAvatar: UIImage(systemName: "person.fill"),
            content: caption,
            emoji: selectedEmoji.isEmpty ? nil : selectedEmoji,
            imageData: data,
            distance: "0m"
        )
    }
    
    // 画像込みの送信用ペイロードが必要な場合の例（任意）
    struct PostPayload {
        let userName: String
        let userAvatar: String
        let content: String
        let emoji: String?
        let imageData: Data?   // ← 画像はここに
        let distance: String
    }
    
    func buildPayload() -> PostPayload {
        PostPayload(
            userName: "あなた",
            userAvatar: "👤",
            content: caption,
            emoji: hasEmoji ? selectedEmoji : nil,
            imageData: selectedImageJPEGData(),   // nilの可能性あり
            distance: "0m"
        )
    }
    
    func reset() {
        currentStep = .caption
        caption = ""
        selectedEmoji = ""
        selectedImage = nil
    }
    
    func toggleEmoji(_ emoji: String) {
        selectedEmoji = selectedEmoji == emoji ? "" : emoji
    }
}

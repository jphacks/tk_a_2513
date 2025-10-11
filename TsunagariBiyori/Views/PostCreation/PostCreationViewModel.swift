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
        case .caption: return isValid
        case .photo: return true
        case .confirm: return true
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
        Post(
            userName: "あなた",
            userAvatar: UIImage(systemName: "person.fill"),
            content: caption,
            image: selectedEmoji.isEmpty ? nil : selectedEmoji,
            distance: "0m"
        )
    }
    
    func reset() {
        currentStep = .caption
        caption = ""
        selectedEmoji = ""
    }
    
    func toggleEmoji(_ emoji: String) {
        selectedEmoji = selectedEmoji == emoji ? "" : emoji
    }
}

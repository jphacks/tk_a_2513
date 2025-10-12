import SwiftUI

struct PostCreationView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = PostCreationViewModel()
    @ObservedObject var timelineViewModel: TimelineViewModel
    
    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ヘッダー
                header
                
                // ステップインジケーター
                stepIndicator
                
                // コンテンツ
                // コンテンツ
                Group {
                    switch viewModel.currentStep {
                    case .photo:
                            PhotoStepView(viewModel: viewModel)
                                .padding(24)
                    case .caption:
                        CaptionStepView(viewModel: viewModel)
                            .padding(24)
                            .frame(maxHeight: .infinity, alignment: .top) // ← スクロールさせない
                    case .confirm:
                        ConfirmStepView(viewModel: viewModel)
                            .padding(24)
                            .frame(maxHeight: .infinity, alignment: .top)
                    }
                }
                
                // 次へボタン
                nextButton
                Spacer()
            }
        }
    }
    
    private var header: some View {
        HStack {
            Button(action: handleBack) {
                Image(systemName: viewModel.currentStep == .photo ? "xmark" : "chevron.left")
                    .font(.system(size: 28))
                    .foregroundColor(.brown)
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            Text(viewModel.stepTitle)
                .font(.honoka(size: 30))
                .foregroundColor(.brown)
            
            Spacer()
            
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
    
    private var stepIndicator: some View {
        HStack(spacing: 12) {
            StepIndicator(isActive: true, isCompleted: viewModel.currentStep != .photo)
            StepIndicator(
                isActive: viewModel.currentStep == .caption || viewModel.currentStep == .confirm,
                isCompleted: viewModel.currentStep == .confirm
            )
            StepIndicator(isActive: viewModel.currentStep == .confirm, isCompleted: false)
        }
        .padding(.vertical, 20)
    }
    
    private var nextButton: some View {
        Button(action: handleNext) {
            Text(viewModel.nextButtonText)
                .font(.honoka(size: 26))
                .foregroundColor(.background)
                .frame(maxWidth: .infinity)
                .frame(height: 70)
                .background(viewModel.canProceed ? Color.accent : Color.gray)
                .cornerRadius(16)
        }
        .disabled(!viewModel.canProceed)
        .padding(24)
    }
    
    private func handleBack() {
        if viewModel.currentStep == .photo {
            dismiss()
        } else {
            viewModel.goToPreviousStep()
        }
    }
    
    private func handleNext() {
        if viewModel.currentStep == .confirm {
            let newPost = viewModel.createPost()
            timelineViewModel.addPost(newPost)
            dismiss()
        } else {
            viewModel.goToNextStep()
        }
    }
}

#Preview {
    TimelineView()
}

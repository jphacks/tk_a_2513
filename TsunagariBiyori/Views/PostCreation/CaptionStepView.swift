import SwiftUI
import UIKit

// MARK: - CaptionStepView
struct CaptionStepView: View {
    @ObservedObject var viewModel: PostCreationViewModel

    var body: some View {
            VStack(alignment: .leading, spacing: 16) {
                Text("今日の出来事を\n書いてみましょう")
                    .font(.honoka(size: 32))
                    .foregroundColor(.brown)
                    .lineSpacing(6)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                ZStack(alignment: .topLeading) {
                    TextEditorWithDoneButton(text: $viewModel.caption)
                        .frame(height: 200)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.accent.opacity(0.3), lineWidth: 4)
                        )
                    
                    if viewModel.caption.isEmpty {
                        Text("テキストを入力")
                            .font(.honoka(size: 18))
                            .foregroundColor(.lightGray.opacity(0.5))
                            .italic()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 12)
                    }
                }
                
                Spacer()
            }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    let vm = PostCreationViewModel()
    return CaptionStepView(viewModel: vm)
        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        .ignoresSafeArea(.keyboard)
}

// MARK: - TextEditorWithDoneButton（UITextViewラッパー）
struct TextEditorWithDoneButton: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 22)
        textView.textColor = .brown
        textView.backgroundColor = .background
        textView.delegate = context.coordinator
        textView.returnKeyType = .done
//        textView.inputAccessoryView = makeAccessoryToolbar(for: textView)
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: TextEditorWithDoneButton
        init(_ parent: TextEditorWithDoneButton) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            if text == "\n" {
                textView.resignFirstResponder()
                return false
            }
            return true
        }
    }

//    private func makeAccessoryToolbar(for textView: UITextView) -> UIToolbar {
//        let toolbar = UIToolbar()
//        toolbar.sizeToFit()
//
//        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        let doneButton = UIBarButtonItem(title: "完了", style: .done, target: textView, action: #selector(textView.resignFirstResponder))
//
//        toolbar.items = [spacer, doneButton]
//        return toolbar
//    }
}

// MARK: - KeyboardDismissModifier（汎用：背景タップでキーボード閉じる）
struct KeyboardDismissModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle()) // タップ領域をView全体に拡張
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                to: nil, from: nil, for: nil)
            }
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        self.modifier(KeyboardDismissModifier())
    }
}

#Preview {
    TimelineView()
}

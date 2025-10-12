import SwiftUI

struct GIFImage: UIViewRepresentable {
    let name: String
    func makeUIView(context: Context) -> UIImageView {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        if let path = Bundle.main.path(forResource: name, ofType: "gif"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let img  = UIImage.animatedImage(withAnimatedGIFData: data) {
            iv.image = img
        }
        return iv
    }
    func updateUIView(_ uiView: UIImageView, context: Context) {}
}
extension UIImage {
    static func animatedImage(withAnimatedGIFData data: Data) -> UIImage? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let count = CGImageSourceGetCount(src)
        var imgs: [UIImage] = []; var dur: TimeInterval = 0
        for i in 0..<count {
            guard let cg = CGImageSourceCreateImageAtIndex(src, i, nil) else { continue }
            let props = CGImageSourceCopyPropertiesAtIndex(src, i, nil) as? [CFString: Any]
            let gif  = props?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
            let dt   = (gif?[kCGImagePropertyGIFUnclampedDelayTime] as? NSNumber)?.doubleValue
            ?? (gif?[kCGImagePropertyGIFDelayTime] as? NSNumber)?.doubleValue
            ?? 0.1
            dur += max(dt, 0.02)
            imgs.append(UIImage(cgImage: cg))
        }
        if dur == 0 { dur = Double(count) / 24.0 }
        return UIImage.animatedImage(with: imgs, duration: dur)
    }
}

struct ImageSlide: View {
    let name: String
    var body: some View {
        ZStack { Color.black.ignoresSafeArea()
            Image(name).resizable().scaledToFit().padding(24)
        }
    }
}

struct TutorialView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var current = 0
    
    // GIFと静止画を混在
    private var pages: [AnyView] = [
        AnyView(ImageSlide(name: "slide1")),
        AnyView(ImageSlide(name: "slide2")),
        AnyView(ImageSlide(name: "slide3")),
        AnyView(ImageSlide(name: "slide4"))/*,*/
//        AnyView(GIFImage(name: "tutorial_step5"))
    ]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            PageView(pages, currentPage: $current)   // ← Binding を渡す
            
            // 例：右上にスキップ（スワイプに干渉しないようヒットテストを狭く）
            VStack {
                HStack {
                    Spacer()
                    Button("終了") { dismiss() }
                        .padding(.top, 12).padding(.trailing, 16).font(.honoka(size: 16))
                }
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
    }
}

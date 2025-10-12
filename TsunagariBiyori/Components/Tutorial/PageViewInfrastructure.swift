import SwiftUI
import UIKit

// SwiftUIのView配列をページング表示
struct PageView<Page: View>: View {
    private let controllers: [UIHostingController<Page>]
    @Binding private var currentPage: Int
    
    init(_ views: [Page], currentPage: Binding<Int>) {
        self.controllers = views.map { UIHostingController(rootView: $0) }
        self._currentPage = currentPage
    }
    
    var body: some View {
        ZStack {
            PageViewController(controllers: controllers, currentPage: $currentPage)
            
            // 右下のドット
            PageControl(numberOfPages: controllers.count, currentPage: $currentPage)
                .padding(.trailing)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .allowsHitTesting(true) // ドット操作したいならtrue
        }
    }
}

// UIPageViewController ラッパー（スワイプでページ変更）
struct PageViewController<Page: View>: UIViewControllerRepresentable {
    let controllers: [UIHostingController<Page>]
    @Binding var currentPage: Int
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    func makeUIViewController(context: Context) -> UIPageViewController {
        let pvc = UIPageViewController(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal
        )
        pvc.dataSource = context.coordinator   // ← スワイプを有効にする
        pvc.delegate  = context.coordinator    // ← スワイプ完了時にcurrentPage更新
        if let first = controllers.first {
            pvc.setViewControllers([first], direction: .forward, animated: false)
        }
        return pvc
    }
    
    func updateUIViewController(_ uiViewController: UIPageViewController, context: Context) {
        guard controllers.indices.contains(currentPage) else { return }
        let target = controllers[currentPage]
        // すでに同じVCなら何もしない
        if uiViewController.viewControllers?.first !== target {
            uiViewController.setViewControllers([target], direction: .forward, animated: true)
        }
    }
    
    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: PageViewController
        init(_ parent: PageViewController) { self.parent = parent }
        
        // 前のページ
        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerBefore viewController: UIViewController) -> UIViewController? {
            guard let index = parent.controllers.firstIndex(of: viewController as! UIHostingController<Page>) else { return nil }
            return index == 0 ? nil : parent.controllers[index - 1]
        }
        // 次のページ
        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerAfter viewController: UIViewController) -> UIViewController? {
            guard let index = parent.controllers.firstIndex(of: viewController as! UIHostingController<Page>) else { return nil }
            return index + 1 < parent.controllers.count ? parent.controllers[index + 1] : nil
        }
        // スワイプ完了で currentPage を反映
        func pageViewController(_ pageViewController: UIPageViewController,
                                didFinishAnimating finished: Bool,
                                previousViewControllers: [UIViewController],
                                transitionCompleted completed: Bool) {
            guard completed,
                  let current = pageViewController.viewControllers?.first as? UIHostingController<Page>,
                  let idx = parent.controllers.firstIndex(of: current) else { return }
            parent.currentPage = idx
        }
    }
}

// UIPageControl ラッパー（ドット操作でも切替OK）
struct PageControl: UIViewRepresentable {
    var numberOfPages: Int
    @Binding var currentPage: Int
    
    func makeUIView(context: Context) -> UIPageControl {
        let control = UIPageControl()
        control.numberOfPages = numberOfPages
        control.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
        return control
    }
    func updateUIView(_ uiView: UIPageControl, context: Context) {
        uiView.numberOfPages = numberOfPages
        uiView.currentPage = currentPage
    }
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    final class Coordinator: NSObject {
        var parent: PageControl
        init(_ parent: PageControl) { self.parent = parent }
        @objc func changed(_ sender: UIPageControl) { parent.currentPage = sender.currentPage }
    }
}

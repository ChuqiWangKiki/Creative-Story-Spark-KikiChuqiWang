import SwiftUI
import UIKit

struct PageCurlView<Page: View>: UIViewControllerRepresentable {
    var pages: [Page]
    @Binding var currentPage: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let pageViewController = UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal)
        pageViewController.dataSource = context.coordinator
        pageViewController.delegate = context.coordinator
        pageViewController.view.backgroundColor = .clear
        return pageViewController
    }

    func updateUIViewController(_ pageViewController: UIPageViewController, context: Context) {
        context.coordinator.parent = self
        guard !context.coordinator.controllers.isEmpty else { return }
        let target = min(max(currentPage, 0), context.coordinator.controllers.count - 1)
        let shown = context.coordinator.index(of: pageViewController.viewControllers?.first)
        if shown == nil {
            pageViewController.setViewControllers([context.coordinator.controllers[target]], direction: .forward, animated: false)
        } else if let shown, shown != target {
            pageViewController.setViewControllers([context.coordinator.controllers[target]], direction: target > shown ? .forward : .reverse, animated: true)
        }
    }

    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: PageCurlView
        var controllers: [UIViewController] = []

        init(_ pageCurlView: PageCurlView) {
            parent = pageCurlView
            controllers = pageCurlView.pages.map { page in
                let hosting = UIHostingController(rootView: page)
                hosting.view.backgroundColor = .white
                return hosting
            }
        }

        func index(of controller: UIViewController?) -> Int? {
            guard let controller else { return nil }
            return controllers.firstIndex(of: controller)
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
            guard let index = index(of: viewController), index > 0 else { return nil }
            return controllers[index - 1]
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
            guard let index = index(of: viewController), index + 1 < controllers.count else { return nil }
            return controllers[index + 1]
        }

        func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            if completed, let index = index(of: pageViewController.viewControllers?.first) {
                parent.currentPage = index
            }
        }
    }
}

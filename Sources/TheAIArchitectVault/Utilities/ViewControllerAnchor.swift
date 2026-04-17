import SwiftUI
import UIKit

/// Captures a `UIViewController` suitable for presenting Google Sign-In flows from SwiftUI.
struct ViewControllerAnchor: UIViewControllerRepresentable {
    final class AnchorViewController: UIViewController {
        var onReady: ((UIViewController) -> Void)?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            onReady?(self)
        }
    }

    var onReady: (UIViewController) -> Void

    func makeUIViewController(context: Context) -> AnchorViewController {
        let vc = AnchorViewController()
        vc.onReady = onReady
        return vc
    }

    func updateUIViewController(_ uiViewController: AnchorViewController, context: Context) {
        uiViewController.onReady = onReady
    }
}

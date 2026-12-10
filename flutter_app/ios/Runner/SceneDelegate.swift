import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var privacyWindow: UIWindow?

  override init() {
    super.init()
    // Observe UIKit directly: do not wait for a Flutter frame or intercept
    // FlutterSceneDelegate's forwarding of lifecycle events to plugins.
    NotificationCenter.default.addObserver(self, selector: #selector(cover(_:)),
      name: UIScene.willDeactivateNotification, object: nil)
    NotificationCenter.default.addObserver(self, selector: #selector(uncover(_:)),
      name: UIScene.didActivateNotification, object: nil)
  }

  @objc private func cover(_ notification: Notification) {
    guard privacyWindow == nil, let scene = notification.object as? UIWindowScene,
          scene === window?.windowScene else { return }
    let cover = UIWindow(windowScene: scene)
    let controller = UIViewController()
    controller.view.backgroundColor = .systemBackground
    cover.rootViewController = controller
    cover.windowLevel = .alert + 1
    cover.isUserInteractionEnabled = false
    privacyWindow = cover
    cover.isHidden = false
  }

  @objc private func uncover(_ notification: Notification) {
    guard let scene = notification.object as? UIWindowScene,
          scene === privacyWindow?.windowScene else { return }
    privacyWindow?.isHidden = true
    privacyWindow = nil
  }
}

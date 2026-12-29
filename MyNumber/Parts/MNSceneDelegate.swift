import UIKit

class MNSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        if let mnWindowScene = scene as? UIWindowScene {
            let mnController = MNViewController()
            let mnWindow = UIWindow(windowScene: mnWindowScene)
            mnWindow.rootViewController = mnController
            mnWindow.makeKeyAndVisible()
            self.window = mnWindow

            if let mnDelegate = UIApplication.shared.delegate as? MNAppDelegate {
                mnDelegate.mnStart(mnController: mnController)
            }
        }
    }
}

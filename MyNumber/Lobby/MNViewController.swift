import UIKit
import SwiftUI

class MNViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let mnSplash = MNSplashView()
        let mnHost = UIHostingController(rootView: mnSplash)
        addChild(mnHost)
        view.addSubview(mnHost.view)
        mnHost.didMove(toParent: self)
        mnHost.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            mnHost.view.topAnchor.constraint(equalTo: view.topAnchor),
            mnHost.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            mnHost.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mnHost.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    func mnOpenWeb(mnStringURL: String) {
        DispatchQueue.main.async {
            MNAppDelegate.mnOrientationLock = .all
            if let mnURL = URL(string: mnStringURL) {
                let mnView = MNDisap(mnTargetURL: mnURL, mnSavesURL: true)
                let mnHost = UIHostingController(rootView: mnView)
                self.mnSetRoot(mnHost)
            }
        }
    }

    func mnOpenWebIfValid(mnStringURL: String) {
        if let mnURL = URL(string: mnStringURL) {
            var mnRequest = URLRequest(url: mnURL)
            mnRequest.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
            mnRequest.timeoutInterval = 15
            URLSession.shared.dataTask(with: mnRequest) { [weak self] mnData, mnResponse, mnError in
                if let mnHTTP = mnResponse as? HTTPURLResponse {
                    if (mnHTTP.statusCode >= 400) {
                        DispatchQueue.main.async {
                            self?.mnOpenApp()
                        }
                        return
                    }
                }
                DispatchQueue.main.async {
                    self?.mnOpenWeb(mnStringURL: mnStringURL)
                }
            }.resume()
        } else {
            mnOpenApp()
        }
    }

    func mnOpenApp() {
        DispatchQueue.main.async {
            let mnStore = MNStore()
            let mnView = MNFrontDoor().environmentObject(mnStore).preferredColorScheme(.light)
            let mnHost = UIHostingController(rootView: mnView)
            self.mnSetRoot(mnHost)
        }
    }

    func mnOpenAppWithPrivacy(mnStringURL: String) {
        DispatchQueue.main.async {
            let mnStore = MNStore()
            let mnView = MNFrontDoor().environmentObject(mnStore).preferredColorScheme(.light)
            let mnHost = UIHostingController(rootView: mnView)
            self.mnSetRoot(mnHost)

            if let mnURL = URL(string: mnStringURL) {
                let mnPrivacy = MNDisap(mnTargetURL: mnURL, mnSavesURL: false, mnShowsButtons: false)
                let mnSheet = UIHostingController(rootView: mnPrivacy)
                mnSheet.modalPresentationStyle = .pageSheet
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    mnHost.present(mnSheet, animated: true)
                }
            }
        }
    }

    func mnSetRoot(_ mnController: UIViewController) {
        if let mnScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            if let mnDelegate = mnScene.delegate as? MNSceneDelegate {
                mnDelegate.window?.rootViewController = mnController
            }
        }
    }
}

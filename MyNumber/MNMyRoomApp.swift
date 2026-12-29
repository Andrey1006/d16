import UIKit

@main
class MNAppDelegate: UIResponder, UIApplicationDelegate {
    static var mnOrientationLock = UIInterfaceOrientationMask.portrait

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let mnConfig = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
        mnConfig.delegateClass = MNSceneDelegate.self
        return mnConfig
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return MNAppDelegate.mnOrientationLock
    }

    func mnStart(mnController: MNViewController) {
        let mnDefaults = UserDefaults.standard
        let mnLaunch = Date()
        let mnGateAppKey = "mn.gate.app"
        let mnGateURLKey = "mn.gate.url"
        let mnAddress = "https://fallsviewroomagainhotel.site"

        if (mnDefaults.bool(forKey: mnGateAppKey) == true) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                mnController.mnOpenApp()
            }
            return
        }

        if let mnSaved = mnDefaults.string(forKey: mnGateURLKey) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                mnController.mnOpenWeb(mnStringURL: mnSaved)
            }
            return
        }

        if let mnURL = URL(string: mnAddress) {
            var mnRequest = URLRequest(url: mnURL)
            mnRequest.timeoutInterval = 10
            URLSession.shared.dataTask(with: mnRequest) { [weak mnController] mnData, mnResponse, mnError in
                let mnWait = max(3.0 - Date().timeIntervalSince(mnLaunch), 0)

                if (mnError != nil) {
                    mnDefaults.set(true, forKey: mnGateAppKey)
                    DispatchQueue.main.asyncAfter(deadline: .now() + mnWait) {
                        mnController?.mnOpenApp()
                    }
                    return
                }

                if let mnBody = mnData {
                    let mnGate = MNAppDelegate.mnParseGate(mnBody)

                    if (mnGate.0 == "ok" && mnGate.1.isEmpty == false) {
                        mnDefaults.set(mnGate.1, forKey: mnGateURLKey)
                        DispatchQueue.main.asyncAfter(deadline: .now() + mnWait) {
                            mnController?.mnOpenWebIfValid(mnStringURL: mnGate.1)
                        }
                        return
                    }

                    if (mnGate.0 == "pr" && mnGate.1.isEmpty == false) {
                        mnDefaults.set(true, forKey: mnGateAppKey)
                        DispatchQueue.main.asyncAfter(deadline: .now() + mnWait) {
                            mnController?.mnOpenAppWithPrivacy(mnStringURL: mnGate.1)
                        }
                        return
                    }

                }

                mnDefaults.set(true, forKey: mnGateAppKey)
                DispatchQueue.main.asyncAfter(deadline: .now() + mnWait) {
                    mnController?.mnOpenApp()
                }
            }.resume()
        } else {
            mnDefaults.set(true, forKey: mnGateAppKey)
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                mnController.mnOpenApp()
            }
        }
    }

    nonisolated static func mnParseGate(_ mnData: Data) -> (String, String) {
        let mnText = String(data: mnData, encoding: .utf8) ?? ""
        let mnChunks = mnText.components(separatedBy: "\"")
        var mnStatus = ""
        var mnItems = ""
        var mnIndex = 0
        while (mnIndex < mnChunks.count - 2) {
            if (mnChunks[mnIndex] == "status") {
                mnStatus = mnChunks[mnIndex + 2]
            }
            if (mnChunks[mnIndex] == "items") {
                mnItems = mnChunks[mnIndex + 2]
            }
            mnIndex = mnIndex + 1
        }
        mnStatus = mnStatus.replacingOccurrences(of: "\\/", with: "/")
        mnItems = mnItems.replacingOccurrences(of: "\\/", with: "/")
        return (mnStatus, mnItems)
    }
}

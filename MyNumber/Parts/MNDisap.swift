import SwiftUI
import WebKit

struct MNDisap: View {
    let mnTargetURL: URL
    var mnSavesURL: Bool = true
    var mnShowsButtons: Bool = true

    var body: some View {
        MNWebBox(mnTargetURL: mnTargetURL, mnSavesURL: mnSavesURL, mnShowsButtons: mnShowsButtons)
            .background(Color.black.ignoresSafeArea())
    }
}

struct MNWebBox: View {
    let mnTargetURL: URL
    let mnSavesURL: Bool
    var mnShowsButtons: Bool = true
    @State private var mnWebView = WKWebView()
    @State private var mnCanGoBack = false
    @State private var mnCanGoForward = false

    var body: some View {
        VStack(spacing: 0) {
            MNWebWrap(mnWebView: $mnWebView, mnTargetURL: mnTargetURL, mnCanGoBack: $mnCanGoBack, mnCanGoForward: $mnCanGoForward, mnSavesURL: mnSavesURL)

            if (mnShowsButtons == true) {
                HStack {
                    Button(action: {
                        if (mnWebView.canGoBack) {
                            mnWebView.goBack()
                        }
                    }) {
                        Image(systemName: "chevron.backward")
                            .font(.title2)
                            .foregroundColor(mnCanGoBack ? .white : .gray)
                    }
                    Spacer()
                    Button(action: {
                        if (mnWebView.canGoForward) {
                            mnWebView.goForward()
                        }
                    }) {
                        Image(systemName: "chevron.forward")
                            .font(.title2)
                            .foregroundColor(mnCanGoForward ? .white : .gray)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 4)
                .background(Color.black)
            }
        }
        .background(Color.black)
    }
}

struct MNWebWrap: UIViewRepresentable {
    @Binding var mnWebView: WKWebView
    let mnTargetURL: URL
    @Binding var mnCanGoBack: Bool
    @Binding var mnCanGoForward: Bool
    let mnSavesURL: Bool

    func makeCoordinator() -> MNWebHelper {
        MNWebHelper(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let mnConfig = WKWebViewConfiguration()
        mnConfig.allowsInlineMediaPlayback = true
        mnConfig.preferences.javaScriptCanOpenWindowsAutomatically = true
        mnConfig.mediaTypesRequiringUserActionForPlayback = []
        mnConfig.defaultWebpagePreferences.allowsContentJavaScript = true
        mnConfig.websiteDataStore = .default()

        let mnWeb = WKWebView(frame: .zero, configuration: mnConfig)
        mnWeb.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        mnWeb.navigationDelegate = context.coordinator
        mnWeb.uiDelegate = context.coordinator
        mnWeb.scrollView.contentInsetAdjustmentBehavior = .never
        mnWeb.allowsBackForwardNavigationGestures = true
        mnWeb.load(URLRequest(url: mnTargetURL))

        DispatchQueue.main.async {
            self.mnWebView = mnWeb
        }
        return mnWeb
    }

    func updateUIView(_ mnView: WKWebView, context: Context) {}
}

class MNWebHelper: NSObject, WKNavigationDelegate, WKUIDelegate {
    var mnParent: MNWebWrap
    var mnPopup: WKWebView?
    var mnCloseButton: UIButton?

    init(_ mnParent: MNWebWrap) {
        self.mnParent = mnParent
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.async {
            self.mnParent.mnCanGoBack = webView.canGoBack
            self.mnParent.mnCanGoForward = webView.canGoForward
            if (self.mnParent.mnSavesURL == true) {
                if let mnFinal = webView.url?.absoluteString {
                    UserDefaults.standard.set(mnFinal, forKey: "mn.gate.url")
                }
            }
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        mnReload(webView)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        mnReload(webView)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        mnReload(webView)
    }

    private func mnReload(_ mnWeb: WKWebView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            mnWeb.reload()
        }
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        let mnNew = WKWebView(frame: webView.bounds, configuration: configuration)
        mnNew.navigationDelegate = self
        mnNew.customUserAgent = webView.customUserAgent
        mnNew.uiDelegate = self
        mnNew.translatesAutoresizingMaskIntoConstraints = false

        if let mnContainer = webView.superview {
            mnContainer.addSubview(mnNew)
            NSLayoutConstraint.activate([
                mnNew.leadingAnchor.constraint(equalTo: mnContainer.leadingAnchor),
                mnNew.trailingAnchor.constraint(equalTo: mnContainer.trailingAnchor),
                mnNew.topAnchor.constraint(equalTo: mnContainer.topAnchor),
                mnNew.bottomAnchor.constraint(equalTo: mnContainer.bottomAnchor)
            ])

            let mnClose = UIButton(type: .system)
            mnClose.setTitle("\u{2715}", for: .normal)
            mnClose.titleLabel?.font = .systemFont(ofSize: 28, weight: .bold)
            mnClose.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            mnClose.tintColor = .white
            mnClose.layer.cornerRadius = 20
            mnClose.translatesAutoresizingMaskIntoConstraints = false
            mnClose.addTarget(self, action: #selector(mnDismissPopup), for: .touchUpInside)
            mnContainer.addSubview(mnClose)
            NSLayoutConstraint.activate([
                mnClose.widthAnchor.constraint(equalToConstant: 40),
                mnClose.heightAnchor.constraint(equalToConstant: 40),
                mnClose.topAnchor.constraint(equalTo: mnContainer.safeAreaLayoutGuide.topAnchor, constant: 10),
                mnClose.trailingAnchor.constraint(equalTo: mnContainer.trailingAnchor, constant: -16)
            ])

            mnPopup = mnNew
            mnCloseButton = mnClose
        }
        return mnNew
    }

    @objc func mnDismissPopup() {
        mnPopup?.removeFromSuperview()
        mnCloseButton?.removeFromSuperview()
        mnPopup = nil
        mnCloseButton = nil
    }

    func webViewDidClose(_ webView: WKWebView) {
        if (webView == mnPopup) {
            mnDismissPopup()
        }
    }

    @available(iOS 15.0, *)
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(.grant)
    }
}

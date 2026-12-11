import SwiftUI
import WebKit
import Network
import UIKit

private enum TeamColors {
    static let orange = Color(red: 238.0 / 255.0, green: 76.0 / 255.0, blue: 35.0 / 255.0)
    static let green = Color(red: 80.0 / 255.0, green: 176.0 / 255.0, blue: 77.0 / 255.0)
}

@MainActor
final class NetworkStatus: ObservableObject {
    @Published private(set) var isConnected = true
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "org.explodingbacon.snouter.network")

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}

struct ContentView: View {
    @StateObject private var network = NetworkStatus()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("SNOUTER SORTER")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.white)
                Spacer()
                Text("FRC 1902")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.95))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(TeamColors.orange)

            if !network.isConnected {
                HStack(spacing: 7) {
                    Image(systemName: "wifi.slash")
                    Text("Offline — using saved content when available")
                        .font(.caption.weight(.medium))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(TeamColors.green)
            }

            SnouterWebView(isConnected: network.isConnected)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TeamColors.green)
        .preferredColorScheme(.light)
    }
}

private struct SnouterWebView: UIViewRepresentable {
    let isConnected: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        // WKWebView uses a persistent website data store so its HTTP cache and
        // site storage (including IndexedDB) survive app launches.
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.isOpaque = false
        webView.backgroundColor = .white
        webView.scrollView.backgroundColor = .white

        URLCache.shared = URLCache(
            memoryCapacity: 32 * 1024 * 1024,
            diskCapacity: 150 * 1024 * 1024,
            diskPath: "snouter-web-cache"
        )

        context.coordinator.load(webView, isConnected: isConnected)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Do not reload when connectivity changes: doing so could interrupt
        // an in-progress inventory edit. The next explicit load uses the
        // appropriate online/offline cache policy.
        context.coordinator.isConnected = isConnected
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var isConnected = true
        private var hasStarted = false

        func load(_ webView: WKWebView, isConnected: Bool) {
            guard !hasStarted,
                  let url = URL(string: "https://snouter-sorter.floot.app") else { return }
            hasStarted = true
            self.isConnected = isConnected

            var request = URLRequest(
                url: url,
                cachePolicy: isConnected ? .returnCacheDataElseLoad : .returnCacheDataDontLoad,
                timeoutInterval: 30
            )
            request.setValue("1", forHTTPHeaderField: "X-Snouter-iOS")
            webView.load(request)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Correct the page viewport on notched iPhones and modern iPads.
            // Some hosted pages omit or ship a desktop-width viewport tag.
            let viewportScript = """
            (() => {
              let meta = document.querySelector('meta[name="viewport"]');
              if (!meta) {
                meta = document.createElement('meta');
                meta.name = 'viewport';
                document.head.appendChild(meta);
              }
              meta.content = 'width=device-width, initial-scale=1, viewport-fit=cover';
              document.documentElement.style.width = '100%';
              document.documentElement.style.maxWidth = '100%';
              if (document.body) {
                document.body.style.maxWidth = '100%';
              }
            })();
            """
            webView.evaluateJavaScript(viewportScript, completionHandler: nil)
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // Keep the app on its own site; external links open in Safari.
            if let url = navigationAction.request.url,
               let host = url.host,
               host != "snouter-sorter.floot.app",
               navigationAction.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }
}

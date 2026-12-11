import SwiftUI
import WebKit

private enum TeamColors {
    static let orange = Color(red: 238.0 / 255.0, green: 76.0 / 255.0, blue: 35.0 / 255.0)
    static let green = Color(red: 80.0 / 255.0, green: 176.0 / 255.0, blue: 77.0 / 255.0)
}

struct ContentView: View {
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
            .padding(.vertical, 13)
            .background(TeamColors.orange)

            SnouterWebView()
                .background(Color.white)
        }
        .background(TeamColors.green)
    }
}

private struct SnouterWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        if let url = URL(string: "https://snouter-sorter.floot.app") {
            webView.load(URLRequest(url: url))
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

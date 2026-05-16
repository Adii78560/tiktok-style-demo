import SwiftUI
import WebKit

struct YouTubePlayerView: UIViewRepresentable {
    let videoKey: String
    var isPlaying: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        // Add message handler to catch JS errors
        let userContentController = WKUserContentController()
        userContentController.add(context.coordinator, name: "videoErrorHandler")
        config.userContentController = userContentController
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        
        // Set a mobile Safari user agent to avoid bot detection/restrictions
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1"
        
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        
        print("📺 YouTubePlayerView: Initializing for key \(videoKey)")
        loadVideo(in: webView)
        return webView
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: YouTubePlayerView
        
        init(_ parent: YouTubePlayerView) {
            self.parent = parent
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "videoErrorHandler", let errorBody = message.body as? String {
                print("❌ YouTubePlayerView JS Error: \(errorBody)")
            }
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ YouTubePlayerView Error (Provisional): \(error.localizedDescription)")
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("✅ YouTubePlayerView: HTML Loaded")
        }
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let script = isPlaying ? "if(window.player && player.playVideo) player.playVideo();" : "if(window.player && player.pauseVideo) player.pauseVideo();"
        uiView.evaluateJavaScript(script)
    }
    
    private func loadVideo(in webView: WKWebView) {
        let urlString = "https://www.youtube.com/embed/\(videoKey)?autoplay=1&mute=0&playsinline=1&controls=0&loop=1&playlist=\(videoKey)&enablejsapi=1&origin=https://www.youtube.com"
        guard let url = URL(string: urlString) else { return }
        webView.load(URLRequest(url: url))
    }
}

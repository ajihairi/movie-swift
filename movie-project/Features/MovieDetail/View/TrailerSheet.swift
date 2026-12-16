//
//  TrailerSheet.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI
import WebKit

struct TrailerPlayerWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        loadVideo(in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    private var appOrigin: String {
        let bundleID = (Bundle.main.bundleIdentifier ?? "com.hamzhya.movieproject").lowercased()
        return "https://\(bundleID)"
    }

    // Video loader ful screen
    private func loadVideo(in webView: WKWebView) {
        let origin = appOrigin
        let encodedOrigin = origin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? origin
        let separator = url.absoluteString.contains("?") ? "&" : "?"
        let source = "\(url.absoluteString)\(separator)origin=\(encodedOrigin)"
            .replacingOccurrences(of: "&", with: "&amp;")

        let html = """
        <!DOCTYPE html>
        <html>
        <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
        <meta name="referrer" content="strict-origin-when-cross-origin">
        <style>
        html, body { margin: 0; padding: 0; width: 100%; height: 100%; background: #000; overflow: hidden; }
        iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
        </style>
        </head>
        <body>
        <iframe
            src="\(source)"
            allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
            allowfullscreen
            referrerpolicy="strict-origin-when-cross-origin">
        </iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: origin))
    }
}

struct TrailerSheet: View {
    let trailer: Trailer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()

            if let embedURL = trailer.embedURL {
                TrailerPlayerWebView(url: embedURL)
                    .ignoresSafeArea()
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(Color.black.opacity(0.55))
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Close trailer")
            .padding(.top, AppMetrics.md)
            .padding(.leading, AppMetrics.lg)
        }
        .background(Color.black)
        .statusBarHidden(true)
    }
}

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
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(Color.app.background)
        webView.scrollView.backgroundColor = UIColor(Color.app.background)
        webView.scrollView.isScrollEnabled = false
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}

struct TrailerSheet: View {
    let trailer: Trailer
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: AppMetrics.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Trailer")
                        .font(.app.label)
                        .textCase(.uppercase)
                        .tracking(1.4)
                        .foregroundStyle(Color.app.textSecondary)
                    Text(trailer.name)
                        .font(.app.cardTitle)
                        .foregroundStyle(Color.app.textPrimary)
                        .lineLimit(1)
                }

                Spacer(minLength: AppMetrics.sm)

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.app.textPrimary)
                        .frame(width: 32, height: 32)
                        .appPill(Color.app.surface, border: Color.app.border)
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Close trailer")
            }
            .padding(AppMetrics.lg)

            Rectangle()
                .fill(Color.app.border)
                .frame(height: 1)

            if let embedURL = trailer.embedURL {
                TrailerPlayerWebView(url: embedURL)
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
            } else {
                StateCard(
                    kind: .error,
                    title: "Trailer unavailable",
                    message: "This video can't be embedded. Open it on YouTube instead."
                )
                .padding(AppMetrics.lg)
            }

            Spacer(minLength: 0)

            if let watchURL = trailer.watchURL {
                Button {
                    openURL(watchURL)
                } label: {
                    Label("Open in YouTube", systemImage: "arrow.up.right.square")
                }
                .buttonStyle(AppButtonStyle(accent: .app.secondary))
                .padding(AppMetrics.lg)
            }
        }
        .background(Color.app.background.ignoresSafeArea())
    }
}

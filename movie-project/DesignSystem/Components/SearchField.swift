//
//  SearchField.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct SearchField: View {
    @Binding var text: String
    var placeholder: String = "Search"
    var onSubmit: (() -> Void)?

    var body: some View {
        HStack(spacing: AppMetrics.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.app.textSecondary)

            TextField(
                "",
                text: $text,
                prompt: Text(placeholder).foregroundStyle(Color.app.textSecondary)
            )
            .font(.app.body)
            .foregroundStyle(Color.app.textPrimary)
            .tint(Color.app.primary)
            .textFieldStyle(.plain)
            .submitLabel(.search)
            .onSubmit {
                onSubmit?()
            }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.app.textSecondary)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Clear")
            }
        }
        .padding(.horizontal, AppMetrics.md)
        .padding(.vertical, 10)
        .appSurface(Color.app.surface, radius: AppMetrics.radiusCard)
    }
}

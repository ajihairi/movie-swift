//
//  StateViews.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct StateCard: View {
    enum Kind {
        case error
        case empty

        var symbol: String {
            switch self {
            case .error: "exclamationmark.triangle"
            case .empty: "tray"
            }
        }

        var accent: Color {
            switch self {
            case .error: .app.secondary
            case .empty: .app.primary
            }
        }
    }

    let kind: Kind
    let title: String
    let message: String
    var retryTitle = "Coba lagi"
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.md) {
            RoundedRectangle(cornerRadius: AppMetrics.radiusSmall, style: .continuous)
                .fill(Color.app.inactiveSurface)
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: kind.symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(kind.accent)
                )

            Text(title)
                .font(.app.section)
                .foregroundStyle(Color.app.textPrimary)

            Text(message)
                .font(.app.body)
                .foregroundStyle(Color.app.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            if let onRetry {
                Button(retryTitle, action: onRetry)
                    .buttonStyle(AppButtonStyle(accent: kind.accent))
                    .padding(.top, AppMetrics.xs)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppMetrics.lg)
        .appSurface(Color.app.surface)
    }
}

struct InfoBanner: View {
    let message: String
    var accent: Color = .app.secondary
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: AppMetrics.sm) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent)
                .padding(.top, 1)

            Text(message)
                .font(.app.meta)
                .foregroundStyle(Color.app.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: AppMetrics.sm)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.app.textSecondary)
                    .frame(width: 24, height: 24)
                    .appPill(
                        Color.app.inactiveSurface,
                        border: Color.app.border
                    )
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Dismiss")
        }
        .padding(AppMetrics.md)
        .appSurface(
            Color.app.surface,
            border: Color.app.border
        )
    }
}

// buat shimmer 
struct SkeletonBlock: View {
    var height: CGFloat = 180

    var body: some View {
        RoundedRectangle(
            cornerRadius: AppMetrics.radiusCard,
            style: .continuous
        )
            .fill(Color.app.inactiveSurface)
            .frame(height: height)
    }
}

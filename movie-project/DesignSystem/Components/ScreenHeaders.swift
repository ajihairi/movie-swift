//
//  ScreenHeaders.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct EyebrowLabel: View {
    let text: String
    var accent: Color = .app.primary

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(accent)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.app.eyebrow)
                .tracking(2)
                .textCase(.uppercase)
                .foregroundStyle(Color.app.textSecondary)
        }
    }
}

struct ScreenHeader: View {
    let eyebrow: String
    let title: String
    var badge: String?
    var subtitle: String?
    var accent: Color = .app.primary

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.sm) {
            EyebrowLabel(text: eyebrow, accent: accent)

            HStack(alignment: .firstTextBaseline, spacing: AppMetrics.sm) {
                Text(title)
                    .font(.app.display)
                    .foregroundStyle(Color.app.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                if let badge {
                    Text(badge)
                        .font(.app.label)
                        .foregroundStyle(Color.app.textPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .appPill(
                            Color.app.inactiveSurface,
                            border: Color.app.border
                        )
                }
            }

            if let subtitle {
                Text(subtitle)
                    .font(.app.body)
                    .foregroundStyle(Color.app.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

//
//  Badges.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct RatingBadge: View {
    let value: Double

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.app.primary)

            Text(TextFormatting.rating(value))
                .font(.app.badge)
                .foregroundStyle(Color.app.textPrimary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .appPill(Color.app.surface, border: Color.app.border)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Rating \(TextFormatting.rating(value))")
    }
}

struct MetaText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.app.meta)
            .foregroundStyle(Color.app.textSecondary)
            .lineLimit(1)
    }
}

struct DotSeparator: View {
    var body: some View {
        Circle()
            .fill(Color.app.textSecondary)
            .frame(width: 3, height: 3)
    }
}

struct InfoChip: View {
    let text: String
    var accent: Color = .app.textSecondary

    var body: some View {
        Text(text)
            .font(.app.label)
            .foregroundStyle(accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .appPill(Color.app.surface, border: Color.app.border)
    }
}

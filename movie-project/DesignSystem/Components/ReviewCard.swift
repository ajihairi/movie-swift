//
//  ReviewCard.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct ReviewCard: View {
    let review: Review

    @State private var expanded = false

    private var isLong: Bool { review.plainContent.count > 320 }

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.md) {
            HStack(alignment: .center, spacing: AppMetrics.sm) {
                Text(TextFormatting.initials(review.displayName))
                    .font(.app.label)
                    .foregroundStyle(Color.app.textPrimary)
                    .frame(width: 36, height: 36)
                    .appPill(Color.app.inactiveSurface, border: Color.app.border)

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.displayName)
                        .font(.app.cardTitle)
                        .foregroundStyle(Color.app.textPrimary)
                        .lineLimit(1)

                    if let date = TextFormatting.date(review.createdAt) {
                        Text(date)
                            .font(.app.meta)
                            .foregroundStyle(Color.app.textSecondary)
                    }
                }

                Spacer(minLength: AppMetrics.sm)

                if let rating = TextFormatting.reviewRating(review.rating) {
                    InfoChip(text: rating, accent: .app.textPrimary)
                }
            }

            Text(review.plainContent)
                .font(.app.body)
                .foregroundStyle(Color.app.disabledBackground)
                .lineSpacing(4)
                .lineLimit(expanded ? nil : 6)
                .fixedSize(horizontal: false, vertical: true)

            if isLong {
                Button(expanded ? "Show less" : "Read more") {
                    expanded.toggle()
                }
                .font(.app.label)
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(Color.app.secondary)
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(AppMetrics.lg)
        .background(Color.app.reviewBackground)
        .accessibilityElement(children: .combine)
    }
}

//
//  PosterCard.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct PosterCard: View {
    let movie: MovieSummary

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.sm) {
            CachedAsyncImage(url: movie.posterURL)
                .aspectRatio(2.0 / 3.0, contentMode: .fit)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppMetrics.radiusCard, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppMetrics.radiusCard, style: .continuous)
                        .strokeBorder(Color.app.border, lineWidth: AppMetrics.border)
                )
                .overlay(alignment: .topLeading) {
                    RatingBadge(value: movie.voteAverage)
                        .padding(AppMetrics.sm)
                }

            Text(movie.title)
                .font(.app.cardTitle)
                .foregroundStyle(Color.app.textPrimary)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                MetaText(text: TextFormatting.year(movie.releaseDate))
                DotSeparator()
                MetaText(text: "\(TextFormatting.compactCount(movie.voteCount)) votes")
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(movie.title), rating \(TextFormatting.rating(movie.voteAverage)), \(TextFormatting.year(movie.releaseDate))"
        )
    }
}

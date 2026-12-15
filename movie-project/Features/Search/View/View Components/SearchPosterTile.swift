//
//  SearchPosterTile.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct SearchPosterTile: View {
    let movie: MovieSummary

    var body: some View {
        GeometryReader { proxy in
            CachedAsyncImage(url: movie.posterURL)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
        }
        .frame(height: 250)
        .clipShape(
            RoundedRectangle(cornerRadius: AppMetrics.radiusSmall, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppMetrics.radiusSmall, style: .continuous)
                .strokeBorder(Color.app.border, lineWidth: AppMetrics.border)
        )
        .accessibilityLabel(movie.title)
    }
}

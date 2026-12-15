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
        .frame(height: 200)
        .accessibilityLabel(movie.title)
    }
}

//
//  MovieDetailViewState.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum MovieDetailState: Equatable {
    case loading
    case loaded(MovieDetail)
    case failed(String)
}

nonisolated enum TrailerState: Equatable {
    case loading
    case available(Trailer)
    case unavailable
    case failed(String)
}

nonisolated struct ReviewsPreview: Equatable, Sendable {
    let reviews: [Review]
    let total: Int
}

nonisolated enum ReviewsPreviewState: Equatable {
    case loading
    case loaded(ReviewsPreview)
    case empty
    case failed(String)
}

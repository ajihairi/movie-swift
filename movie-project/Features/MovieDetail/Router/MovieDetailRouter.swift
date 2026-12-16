//
//  MovieDetailRouter.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
protocol MovieDetailRouting: AnyObject {
    func showReviews(_ movie: MovieSummary)
}

extension AppRouter: MovieDetailRouting {
    func showReviews(_ movie: MovieSummary) {
        push(.reviews(movie: movie))
    }
}

//
//  GenresRouter.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
protocol GenresRouting: AnyObject {
    func showMovies(genre: Genre, allGenres: [Genre])
}

extension AppRouter: GenresRouting {
    func showMovies(genre: Genre, allGenres: [Genre]) {
        push(.movies(genre: genre, allGenres: allGenres))
    }
}

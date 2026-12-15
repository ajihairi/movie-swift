//
//  GenresInteractor.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class GenresInteractor {
    private let service: MovieServiceProtocol

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func loadGenres(sort: GenreSortOption) async throws -> [Genre] {
        try await service.genres(sort: sort)
    }

    /// Featured movie per genre: ambil backdrop/poster movie populer pertama untuk background cell/row Genres.
    func loadFeaturedImage(genreID: Int) async throws -> URL? {
        let featured = try await service.featuredMovie(genreID: genreID)
        return featured?.backdropURL ?? featured?.posterURL
    }
}

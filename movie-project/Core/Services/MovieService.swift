//
//  MovieService.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

protocol MovieServiceProtocol: Sendable {
    func genres(sort: GenreSortOption) async throws -> [Genre]
    func exploreMovies(page: Int) async throws -> Page<MovieSummary>
    func searchMovies(query: String, page: Int) async throws -> Page<MovieSummary>
}

struct MovieService: MovieServiceProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }

    func genres(sort: GenreSortOption) async throws -> [Genre] {
        let response: GenreResponse = try await client.get(.genres(sort: sort))
        return response.genres
    }

    func exploreMovies(page: Int) async throws -> Page<MovieSummary> {
        try await client.get(.exploreMovies(page: page))
    }

    func searchMovies(query: String, page: Int) async throws -> Page<MovieSummary> {
        try await client.get(.searchMovies(query: query, page: page))
    }
}

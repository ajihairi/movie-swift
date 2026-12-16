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
    func movies(genreID: Int, sort: MovieSort, page: Int) async throws -> Page<MovieSummary>
    func detail(id: Int) async throws -> MovieDetail
    func videos(id: Int) async throws -> [Trailer]
    func reviews(id: Int, page: Int) async throws -> Page<Review>
    func featuredMovie(genreID: Int) async throws -> MovieSummary?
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

    func movies(genreID: Int, sort: MovieSort, page: Int) async throws -> Page<MovieSummary> {
        try await client.get(.movies(genreID: genreID, sort: sort, page: page))
    }

    func detail(id: Int) async throws -> MovieDetail {
        try await client.get(.detail(id: id))
    }

    func videos(id: Int) async throws -> [Trailer] {
        let response: VideosResponse = try await client.get(.videos(id: id))
        return response.results
    }

    func reviews(id: Int, page: Int) async throws -> Page<Review> {
        try await client.get(.reviews(id: id, page: page))
    }

    /// Featured movie per genre untuk background cell/row Genres (movie populer pertama di genre tsb).
    func featuredMovie(genreID: Int) async throws -> MovieSummary? {
        let response: Page<MovieSummary> = try await client.get(.featuredMovie(genreID: genreID))
        return response.results.first
    }
}

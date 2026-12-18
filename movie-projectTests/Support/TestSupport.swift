//
//  TestSupport.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
@testable import movie_project

final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

// MARK: - Fixtures

nonisolated enum TestFixtures {
    static func genre(id: Int = 1, name: String = "Action") -> Genre {
        Genre(id: id, name: name)
    }

    static func movie(
        id: Int = 1,
        title: String = "Test Movie",
        overview: String = "A short overview.",
        posterPath: String? = "/poster.jpg",
        backdropPath: String? = "/backdrop.jpg",
        releaseDate: String? = "2024-05-01",
        voteAverage: Double = 7.0,
        voteCount: Int = 1200
    ) -> MovieSummary {
        MovieSummary(
            id: id,
            title: title,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            voteCount: voteCount
        )
    }

    static func detail(
        id: Int = 1,
        title: String = "Test Detail",
        tagline: String? = "A tagline",
        overview: String = "A longer detail overview.",
        posterPath: String? = "/detail-poster.jpg",
        backdropPath: String? = "/detail-backdrop.jpg",
        releaseDate: String? = "2024-05-01",
        runtime: Int? = 125,
        voteAverage: Double = 7.4,
        voteCount: Int = 2400,
        status: String? = "Released",
        genres: [Genre] = [Genre(id: 28, name: "Action")]
    ) -> MovieDetail {
        MovieDetail(
            id: id,
            title: title,
            tagline: tagline,
            overview: overview,
            posterPath: posterPath,
            backdropPath: backdropPath,
            releaseDate: releaseDate,
            runtime: runtime,
            voteAverage: voteAverage,
            voteCount: voteCount,
            status: status,
            genres: genres
        )
    }

    static func review(
        id: String = "r1",
        author: String = "author",
        content: String = "A review body",
        createdAt: String? = "2026-01-02T10:00:00.000Z",
        authorName: String? = "Reviewer",
        rating: Double? = 8.0,
        includeAuthorDetails: Bool = true
    ) -> Review {
        Review(
            id: id,
            author: author,
            content: content,
            createdAt: createdAt,
            authorDetails: includeAuthorDetails
                ? Review.AuthorDetails(name: authorName, username: author, rating: rating)
                : nil
        )
    }

    static func trailer(
        id: String = "v1",
        key: String = "abc123",
        name: String = "Official Trailer",
        site: String = "YouTube",
        type: String = "Trailer",
        official: Bool = true
    ) -> Trailer {
        Trailer(
            id: id,
            key: key,
            name: name,
            site: site,
            type: type,
            official: official
        )
    }

    static func page<Item: Decodable & Sendable>(
        _ items: [Item],
        page: Int = 1,
        totalPages: Int = 1,
        totalResults: Int? = nil
    ) -> Page<Item> {
        Page(
            page: page,
            results: items,
            totalPages: totalPages,
            totalResults: totalResults ?? items.count
        )
    }
}

// MARK: - Mock service

final class MockMovieService: MovieServiceProtocol, @unchecked Sendable {
    var genresHandler: ((GenreSortOption) async throws -> [Genre])?
    var exploreHandler: ((Int) async throws -> Page<MovieSummary>)?
    var searchHandler: ((String, Int) async throws -> Page<MovieSummary>)?
    var moviesHandler: ((Int, MovieSort, Int) async throws -> Page<MovieSummary>)?
    var detailHandler: ((Int) async throws -> MovieDetail)?
    var videosHandler: ((Int) async throws -> [Trailer])?
    var reviewsHandler: ((Int, Int) async throws -> Page<Review>)?
    var featuredHandler: ((Int) async throws -> MovieSummary?)?

    private(set) var requestedGenreSorts: [GenreSortOption] = []
    private(set) var requestedExplorePages: [Int] = []
    private(set) var requestedSearch: [(query: String, page: Int)] = []
    private(set) var requestedMoviePages: [(genreID: Int, sort: MovieSort, page: Int)] = []
    private(set) var requestedDetailIDs: [Int] = []
    private(set) var requestedVideoIDs: [Int] = []
    private(set) var requestedReviewPages: [(id: Int, page: Int)] = []
    private(set) var requestedFeaturedGenreIDs: [Int] = []

    func genres(sort: GenreSortOption) async throws -> [Genre] {
        requestedGenreSorts.append(sort)
        guard let genresHandler else { throw APIError.invalidResponse }
        return try await genresHandler(sort)
    }

    func exploreMovies(page: Int) async throws -> Page<MovieSummary> {
        requestedExplorePages.append(page)
        guard let exploreHandler else { throw APIError.invalidResponse }
        return try await exploreHandler(page)
    }

    func searchMovies(query: String, page: Int) async throws -> Page<MovieSummary> {
        requestedSearch.append((query, page))
        guard let searchHandler else { throw APIError.invalidResponse }
        return try await searchHandler(query, page)
    }

    func movies(genreID: Int, sort: MovieSort, page: Int) async throws -> Page<MovieSummary> {
        requestedMoviePages.append((genreID, sort, page))
        guard let moviesHandler else { throw APIError.invalidResponse }
        return try await moviesHandler(genreID, sort, page)
    }

    func detail(id: Int) async throws -> MovieDetail {
        requestedDetailIDs.append(id)
        guard let detailHandler else { throw APIError.invalidResponse }
        return try await detailHandler(id)
    }

    func videos(id: Int) async throws -> [Trailer] {
        requestedVideoIDs.append(id)
        guard let videosHandler else { throw APIError.invalidResponse }
        return try await videosHandler(id)
    }

    func reviews(id: Int, page: Int) async throws -> Page<Review> {
        requestedReviewPages.append((id, page))
        guard let reviewsHandler else { throw APIError.invalidResponse }
        return try await reviewsHandler(id, page)
    }

    func featuredMovie(genreID: Int) async throws -> MovieSummary? {
        requestedFeaturedGenreIDs.append(genreID)
        guard let featuredHandler else { throw APIError.invalidResponse }
        return try await featuredHandler(genreID)
    }
}

// MARK: - Spy routers

final class SpyGenresRouter: GenresRouting {
    private(set) var shownGenre: Genre?
    private(set) var shownAllGenres: [Genre] = []

    func showMovies(genre: Genre, allGenres: [Genre]) {
        shownGenre = genre
        shownAllGenres = allGenres
    }
}

final class SpyMoviesRouter: MoviesRouting {
    private(set) var shownMovie: MovieSummary?

    func showDetail(_ movie: MovieSummary) {
        shownMovie = movie
    }
}

final class SpyMovieDetailRouter: MovieDetailRouting {
    private(set) var shownReviewsMovie: MovieSummary?

    func showReviews(_ movie: MovieSummary) {
        shownReviewsMovie = movie
    }
}

final class SpySearchRouter: SearchRouting {
    private(set) var shownMovie: MovieSummary?

    func showDetail(_ movie: MovieSummary) {
        shownMovie = movie
    }
}

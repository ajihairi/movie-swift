//
//  MoviesInteractor.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated struct MoviesBatch: Equatable, Sendable {
    let movies: [MovieSummary]
    let page: Int
    let totalPages: Int
    let totalResults: Int
    let hasMore: Bool
}

@MainActor
final class MoviesInteractor {
    private let service: MovieServiceProtocol
    private var genreID: Int
    private var sort: MovieSort
    private var page = 0
    private var totalPages = 0
    private var seen = Set<Int>()
    private var generation = 0
    private var activeGeneration: Int?

    init(service: MovieServiceProtocol, genreID: Int, sort: MovieSort = .popular) {
        self.service = service
        self.genreID = genreID
        self.sort = sort
    }

    var hasMore: Bool { page < totalPages }
    var currentPage: Int { page }

    func configure(genreID: Int? = nil, sort: MovieSort? = nil) {
        var changed = false
        if let genreID, genreID != self.genreID {
            self.genreID = genreID
            changed = true
        }
        if let sort, sort != self.sort {
            self.sort = sort
            changed = true
        }
        if changed {
            reset()
        }
    }

    func loadFirstPage() async throws -> MoviesBatch {
        let token = generation
        guard activeGeneration != token else { throw CancellationError() }
        activeGeneration = token
        defer {
            if activeGeneration == token {
                activeGeneration = nil
            }
        }

        let response = try await service.movies(genreID: genreID, sort: sort, page: 1)
        guard token == generation else { throw CancellationError() }

        var freshSeen = Set<Int>()
        let fresh = response.results.filter { freshSeen.insert($0.id).inserted }
        seen = freshSeen
        page = response.page
        totalPages = response.totalPages
        if fresh.isEmpty {
            totalPages = min(totalPages, page)
        }

        return MoviesBatch(
            movies: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: page < totalPages
        )
    }

    func loadNextPage() async throws -> MoviesBatch {
        let token = generation
        guard activeGeneration != token else { throw CancellationError() }
        activeGeneration = token
        defer {
            if activeGeneration == token {
                activeGeneration = nil
            }
        }

        let response = try await service.movies(genreID: genreID, sort: sort, page: page + 1)
        guard token == generation else { throw CancellationError() }

        page = response.page
        totalPages = max(totalPages, response.totalPages)
        let fresh = response.results.filter { seen.insert($0.id).inserted }
        let exhausted = response.results.isEmpty || fresh.isEmpty
        if exhausted {
            totalPages = min(totalPages, page)
        }

        return MoviesBatch(
            movies: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: !exhausted && page < totalPages
        )
    }

    private func reset() {
        page = 0
        totalPages = 0
        seen.removeAll()
        generation += 1
    }
}

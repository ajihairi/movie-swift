//
//  ReviewsInteractor.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated struct ReviewBatch: Equatable, Sendable {
    let reviews: [Review]
    let page: Int
    let totalPages: Int
    let totalResults: Int
    let hasMore: Bool
}

@MainActor
final class ReviewsInteractor {
    private let service: MovieServiceProtocol
    private let movieID: Int
    private var page = 0
    private var totalPages = 0
    private var seen = Set<String>()
    private var generation = 0
    private var activeGeneration: Int?

    init(service: MovieServiceProtocol, movieID: Int) {
        self.service = service
        self.movieID = movieID
    }

    var hasMore: Bool { page < totalPages }
    var currentPage: Int { page }

    func loadFirstPage() async throws -> ReviewBatch {
        generation += 1
        let token = generation
        activeGeneration = token
        defer {
            if activeGeneration == token {
                activeGeneration = nil
            }
        }

        let response = try await service.reviews(id: movieID, page: 1)
        guard token == generation else { throw CancellationError() }

        var freshSeen = Set<String>()
        let fresh = response.results.filter { freshSeen.insert($0.id).inserted }
        seen = freshSeen
        page = response.page
        totalPages = response.totalPages
        if fresh.isEmpty {
            totalPages = min(totalPages, page)
        }

        return ReviewBatch(
            reviews: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: page < totalPages
        )
    }

    func loadNextPage() async throws -> ReviewBatch {
        let token = generation
        guard activeGeneration != token else { throw CancellationError() }
        activeGeneration = token
        defer {
            if activeGeneration == token {
                activeGeneration = nil
            }
        }

        let response = try await service.reviews(id: movieID, page: page + 1)
        guard token == generation else { throw CancellationError() }

        page = response.page
        totalPages = max(totalPages, response.totalPages)
        let fresh = response.results.filter { seen.insert($0.id).inserted }
        let exhausted = response.results.isEmpty || fresh.isEmpty
        if exhausted {
            totalPages = min(totalPages, page)
        }

        return ReviewBatch(
            reviews: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: !exhausted && page < totalPages
        )
    }
}

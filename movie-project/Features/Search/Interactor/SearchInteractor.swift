//
//  SearchInteractor.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

// biar ga kebawa ke @MainActor, aman di service/bg
nonisolated struct SearchBatch: Equatable, Sendable {
    let movies: [MovieSummary]
    let page: Int
    let totalPages: Int
    let totalResults: Int
    let hasMore: Bool
}

@MainActor
final class SearchInteractor {
    private let service: MovieServiceProtocol
    private var page = 0
    private var totalPages = 0
    private var seen = Set<Int>()
    private var activeMode: SearchMode?

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    var hasMore: Bool { page < totalPages }

    func loadFirstPage(mode: SearchMode) async throws -> SearchBatch {
        let requestedPage: Int
        switch mode {
        case .explore:
            requestedPage = Int.random(in: 1...5)
        case .keyword:
            requestedPage = 1
        }

        let response = try await fetch(mode: mode, page: requestedPage)
        var freshSeen = Set<Int>()
        let fresh = response.results.filter { freshSeen.insert($0.id).inserted }

        seen = freshSeen
        page = response.page
        totalPages = response.totalPages
        activeMode = mode

        return SearchBatch(
            movies: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: page < totalPages
        )
    }

    func loadNextPage() async throws -> SearchBatch {
        guard let activeMode else { throw APIError.invalidResponse }

        let response = try await fetch(mode: activeMode, page: page + 1)
        page = response.page
        totalPages = max(totalPages, response.totalPages)
        let fresh = response.results.filter { seen.insert($0.id).inserted }

        return SearchBatch(
            movies: fresh,
            page: page,
            totalPages: totalPages,
            totalResults: response.totalResults,
            hasMore: page < totalPages
        )
    }

    private func fetch(mode: SearchMode, page: Int) async throws -> Page<MovieSummary> {
        switch mode {
        case .explore:
            try await service.exploreMovies(page: page)
        case .keyword(let query):
            try await service.searchMovies(query: query, page: page)
        }
    }
}

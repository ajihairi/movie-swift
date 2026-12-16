//
//  MovieDetailInteractor.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class MovieDetailInteractor {
    private let service: MovieServiceProtocol

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func loadDetail(id: Int) async throws -> MovieDetail {
        try await service.detail(id: id)
    }

    func loadTrailer(id: Int) async throws -> Trailer? {
        let videos = try await service.videos(id: id)
        return TrailerPicker.best(from: videos)
    }

    func loadReviewsPreview(id: Int) async throws -> ReviewsPreview {
        let page = try await service.reviews(id: id, page: 1)
        return ReviewsPreview(reviews: Array(page.results.prefix(3)), total: page.totalResults)
    }
}

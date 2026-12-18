//
//  ReviewsInteractorTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct ReviewsInteractorTests {
    /// Cek halaman pertama review buang duplikat.
    @Test func loadFirstPageRemovesDuplicateReviews() async throws {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in
            TestFixtures.page(
                [
                    TestFixtures.review(id: "r1"),
                    TestFixtures.review(id: "r1"),
                    TestFixtures.review(id: "r2"),
                ],
                page: 1,
                totalPages: 2
            )
        }
        let interactor = ReviewsInteractor(service: service, movieID: 1)

        let batch = try await interactor.loadFirstPage()

        #expect(batch.reviews.map(\.id) == ["r1", "r2"])
        #expect(batch.hasMore)
    }

    /// Cek halaman berikutnya skip review yang udah muncul.
    @Test func loadNextPageRemovesReviewsSeenOnEarlierPages() async throws {
        let service = MockMovieService()
        service.reviewsHandler = { _, page in
            if page == 1 {
                return TestFixtures.page([TestFixtures.review(id: "r1")], page: 1, totalPages: 3)
            }
            return TestFixtures.page(
                [TestFixtures.review(id: "r1"), TestFixtures.review(id: "r2")],
                page: 2,
                totalPages: 3
            )
        }
        let interactor = ReviewsInteractor(service: service, movieID: 1)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.reviews.map(\.id) == ["r2"])
        #expect(batch.hasMore)
    }

    /// Cek halaman berikutnya isinya duplikat semua, dianggap habis.
    @Test func loadNextPageWithOnlyDuplicatesMarksEnd() async throws {
        let service = MockMovieService()
        service.reviewsHandler = { _, page in
            if page == 1 {
                return TestFixtures.page([TestFixtures.review(id: "r1")], page: 1, totalPages: 3)
            }
            return TestFixtures.page([TestFixtures.review(id: "r1")], page: 2, totalPages: 3)
        }
        let interactor = ReviewsInteractor(service: service, movieID: 1)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.reviews.isEmpty)
        #expect(!batch.hasMore)
        #expect(!interactor.hasMore)
    }

    /// Cek halaman berikutnya kosong tandain udah habis.
    @Test func loadNextPageWithEmptyResultsMarksEnd() async throws {
        let service = MockMovieService()
        service.reviewsHandler = { _, page in
            if page == 1 {
                return TestFixtures.page([TestFixtures.review(id: "r1")], page: 1, totalPages: 3)
            }
            return TestFixtures.page([], page: 2, totalPages: 3)
        }
        let interactor = ReviewsInteractor(service: service, movieID: 1)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.reviews.isEmpty)
        #expect(!batch.hasMore)
    }
}

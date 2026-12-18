//
//  MoviesInteractorTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct MoviesInteractorTests {
    /// Cek halaman pertama buang movie duplikat.
    @Test func loadFirstPageRemovesDuplicateMovies() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page(
                [
                    TestFixtures.movie(id: 1),
                    TestFixtures.movie(id: 1),
                    TestFixtures.movie(id: 2),
                ],
                page: 1,
                totalPages: 3
            )
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)

        let batch = try await interactor.loadFirstPage()

        #expect(batch.movies.map(\.id) == [1, 2])
        #expect(batch.hasMore)
        #expect(interactor.currentPage == 1)
    }

    /// Cek halaman pertama kosong dianggap end of pagination.
    @Test func loadFirstPageWithNoMoviesIsEndOfPagination() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page([], page: 1, totalPages: 3)
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)

        let batch = try await interactor.loadFirstPage()

        #expect(batch.movies.isEmpty)
        #expect(!batch.hasMore)
        #expect(!interactor.hasMore)
    }

    /// Cek halaman berikutnya skip movie yang sudah muncul.
    @Test func loadNextPageSkipsMoviesSeenOnEarlierPages() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page(
                    [TestFixtures.movie(id: 1), TestFixtures.movie(id: 2)],
                    page: 1,
                    totalPages: 3
                )
            }
            return TestFixtures.page(
                [TestFixtures.movie(id: 2), TestFixtures.movie(id: 3)],
                page: 2,
                totalPages: 3
            )
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.movies.map(\.id) == [3])
        #expect(batch.page == 2)
        #expect(batch.hasMore)
    }

    /// Cek halaman berikutnya kosong tandain sudah habis.
    @Test func loadNextPageWithEmptyResultsMarksEnd() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page([TestFixtures.movie(id: 1)], page: 1, totalPages: 3)
            }
            return TestFixtures.page([], page: 2, totalPages: 3)
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.movies.isEmpty)
        #expect(!batch.hasMore)
        #expect(!interactor.hasMore)
    }

    /// Cek halaman berikutnya isi duplikat semua dianggap habis.
    @Test func loadNextPageWithOnlyDuplicatesMarksEnd() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page([TestFixtures.movie(id: 1)], page: 1, totalPages: 3)
            }
            return TestFixtures.page([TestFixtures.movie(id: 1)], page: 2, totalPages: 3)
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)
        _ = try await interactor.loadFirstPage()

        let batch = try await interactor.loadNextPage()

        #expect(batch.movies.isEmpty)
        #expect(!batch.hasMore)
    }

    /// Cek ganti genre reset page dan mulai lagi dari halaman 1.
    @Test func configureNewGenreResetsPagination() async throws {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page([TestFixtures.movie(id: 1)], page: 1, totalPages: 3)
        }
        let interactor = MoviesInteractor(service: service, genreID: 28)
        _ = try await interactor.loadFirstPage()

        interactor.configure(genreID: 35)

        #expect(interactor.currentPage == 0)
        #expect(!interactor.hasMore)

        _ = try await interactor.loadFirstPage()
        #expect(service.requestedMoviePages.last?.genreID == 35)
        #expect(service.requestedMoviePages.last?.page == 1)
    }
}

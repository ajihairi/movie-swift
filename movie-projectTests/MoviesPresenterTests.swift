//
//  MoviesPresenterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct MoviesPresenterTests {
    private let genre = Genre(id: 28, name: "Action")

    @MainActor
    private func makePresenter(
        service: MockMovieService,
        router: SpyMoviesRouter? = nil,
        genre: Genre? = nil
    ) -> MoviesPresenter {
        let selectedGenre = genre ?? self.genre
        let interactor = MoviesInteractor(service: service, genreID: selectedGenre.id)
        return MoviesPresenter(
            interactor: interactor,
            router: router ?? SpyMoviesRouter(),
            genre: selectedGenre,
            allGenres: [Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy")]
        )
    }

    /// Cek buka screen Movies load halaman pertama dan info page.
    @Test func onAppearLoadsFirstPage() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page(
                [TestFixtures.movie(id: 1), TestFixtures.movie(id: 2)],
                page: 1,
                totalPages: 2,
                totalResults: 12
            )
        }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .loaded)
        #expect(presenter.movies.map(\.id) == [1, 2])
        #expect(presenter.footer == .none)
        #expect(presenter.pageInfo == "PAGE 1 OF 2")
        #expect(presenter.totalResults == 12)
    }

    /// Cek halaman pertama kosong masuk state empty.
    @Test func firstPageWithNoMoviesShowsEmptyState() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in TestFixtures.page([], page: 1, totalPages: 1) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .empty)
        #expect(presenter.footer == .none)
    }

    /// Cek gagal load pertama Search masuk state error.
    @Test func firstPageFailureShowsErrorState() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in throw APIError.status(500) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .error(APIError.status(500).userMessage))
        #expect(presenter.movies.isEmpty)
    }

    /// Cek scroll dekat bawah load halaman review berikutnya.
    @Test func nearBottomLoadsNextPage() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page(
                    [1, 2, 3, 4].map { TestFixtures.movie(id: $0) },
                    page: 1,
                    totalPages: 2,
                    totalResults: 5
                )
            }
            return TestFixtures.page(
                [TestFixtures.movie(id: 5)],
                page: 2,
                totalPages: 2,
                totalResults: 5
            )
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.movies[3])

        #expect(presenter.movies.map(\.id) == [1, 2, 3, 4, 5])
        #expect(presenter.footer == .end)
        #expect(presenter.pageInfo == "PAGE 2 OF 2")
    }

    /// Cek gagal load more Search tampil error footer dan retry pulih.
    @Test func nextPageFailureShowsFooterErrorAndRetryRecovers() async {
        let service = MockMovieService()
        var shouldFailNextPage = true
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page(
                    [1, 2, 3, 4].map { TestFixtures.movie(id: $0) },
                    page: 1,
                    totalPages: 2
                )
            }
            if shouldFailNextPage {
                throw APIError.status(500)
            }
            return TestFixtures.page([TestFixtures.movie(id: 5)], page: 2, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.movies[3])

        #expect(presenter.movies.count == 4)
        #expect(presenter.footer == .error(APIError.status(500).userMessage))

        shouldFailNextPage = false
        await presenter.retryFooter()

        #expect(presenter.movies.map(\.id) == [1, 2, 3, 4, 5])
        #expect(presenter.footer == .end)
    }

    /// Cek halaman berikutnya kosong tampil footer end.
    @Test func nextPageWithNoMoviesShowsEndFooter() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, page in
            if page == 1 {
                return TestFixtures.page(
                    [1, 2, 3, 4].map { TestFixtures.movie(id: $0) },
                    page: 1,
                    totalPages: 2
                )
            }
            return TestFixtures.page([], page: 2, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.movies[3])

        #expect(presenter.movies.count == 4)
        #expect(presenter.footer == .end)
    }

    /// Cek refresh Search gagal tetap simpan movie lama dan tampil banner.
    @Test func refreshFailureKeepsMoviesAndShowsBanner() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page([TestFixtures.movie(id: 1)], page: 1, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        service.moviesHandler = { _, _, _ in throw APIError.transport(.notConnectedToInternet) }
        await presenter.refresh()

        #expect(presenter.state == .loaded)
        #expect(presenter.movies.map(\.id) == [1])
        #expect(presenter.banner == APIError.transport(.notConnectedToInternet).userMessage)
    }

    /// Cek pilih genre lain load ulang dari halaman pertama.
    @Test func selectGenreReloadsFromFirstPage() async {
        let service = MockMovieService()
        service.moviesHandler = { genreID, _, _ in
            TestFixtures.page([TestFixtures.movie(id: genreID)], page: 1, totalPages: 1)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.selectGenre(Genre(id: 35, name: "Comedy"))

        #expect(presenter.selectedGenre.id == 35)
        #expect(presenter.movies.map(\.id) == [35])
        #expect(service.requestedMoviePages.last?.genreID == 35)
        #expect(service.requestedMoviePages.last?.page == 1)
    }

    /// Cek ganti sort load ulang dari halaman pertama.
    @Test func selectSortReloadsFromFirstPage() async {
        let service = MockMovieService()
        service.moviesHandler = { _, sort, _ in
            TestFixtures.page([TestFixtures.movie(title: sort.title)], page: 1, totalPages: 1)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.selectSort(.topRated)

        #expect(presenter.sort == .topRated)
        #expect(presenter.movies.first?.title == "Top Rated")
        #expect(service.requestedMoviePages.last?.sort == .topRated)
        #expect(service.requestedMoviePages.last?.page == 1)
    }

    /// Cek tap movie hasil Search route ke MovieDetail.
    @Test func openMovieRoutesToDetail() async {
        let service = MockMovieService()
        service.moviesHandler = { _, _, _ in
            TestFixtures.page([TestFixtures.movie(id: 7)], page: 1, totalPages: 1)
        }
        let router = SpyMoviesRouter()
        let presenter = makePresenter(service: service, router: router)
        await presenter.onAppear()

        presenter.open(presenter.movies[0])

        #expect(router.shownMovie?.id == 7)
    }
}

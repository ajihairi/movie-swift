//
//  SearchPresenterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct SearchPresenterTests {
    @MainActor
    private func makePresenter(
        service: MockMovieService,
        router: SpySearchRouter? = nil
    ) -> SearchPresenter {
        let interactor = SearchInteractor(service: service)
        return SearchPresenter(interactor: interactor, router: router ?? SpySearchRouter())
    }

    /// Cek buka Search langsung load mode Explore.
    @Test func onAppearLoadsExploreMovies() async {
        let service = MockMovieService()
        service.exploreHandler = { page in
            TestFixtures.page(
                [TestFixtures.movie(id: 1), TestFixtures.movie(id: 2)],
                page: page,
                totalPages: page + 1
            )
        }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .loaded)
        #expect(presenter.movies.map(\.id) == [1, 2])
        #expect(service.requestedExplorePages.count == 1)
        #expect(service.requestedSearch.isEmpty)
    }

    /// Cek Explore kosong masuk state empty.
    @Test func emptyExploreShowsEmptyState() async {
        let service = MockMovieService()
        service.exploreHandler = { page in
            TestFixtures.page([], page: page, totalPages: page)
        }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .empty)
        #expect(presenter.footer == .none)
    }

    /// Cek gagal load pertama Search masuk state error.
    @Test func firstPageFailureShowsErrorState() async {
        let service = MockMovieService()
        service.exploreHandler = { _ in throw APIError.status(500) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .error(APIError.status(500).userMessage))
    }

    /// Cek search keyword pake endpoint search + query di-trim.
    @Test func searchingWithKeywordUsesSearchEndpointAndTrimsQuery() async {
        let service = MockMovieService()
        service.searchHandler = { _, _ in
            TestFixtures.page([TestFixtures.movie(id: 10)], page: 1, totalPages: 1)
        }
        let presenter = makePresenter(service: service)

        presenter.updateQuery("  matrix  ")
        await presenter.submitSearch()

        #expect(presenter.query == "matrix")
        #expect(service.requestedSearch.first?.query == "matrix")
        #expect(service.requestedSearch.first?.page == 1)
        #expect(service.requestedExplorePages.isEmpty)
        #expect(presenter.state == .loaded)
        #expect(presenter.movies.map(\.id) == [10])
    }

    /// Cek query dikosongin balik ke mode Explore.
    @Test func clearingQueryReturnsToExploreMode() async {
        let service = MockMovieService()
        service.exploreHandler = { page in
            TestFixtures.page([TestFixtures.movie(id: 1)], page: page, totalPages: page + 1)
        }
        service.searchHandler = { _, _ in
            TestFixtures.page([TestFixtures.movie(id: 10)], page: 1, totalPages: 1)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()
        presenter.updateQuery("batman")
        await presenter.submitSearch()

        presenter.updateQuery("   ")
        await presenter.submitSearch()

        #expect(presenter.query == "")
        #expect(service.requestedSearch.count == 1)
        #expect(service.requestedExplorePages.count == 2)
        #expect(presenter.movies.map(\.id) == [1])
    }

    /// Cek scroll deket bawah load halaman berikutnya + buang duplikat.
    @Test func nearBottomLoadsNextPageAndRemovesDuplicates() async {
        let service = MockMovieService()
        var callCount = 0
        service.exploreHandler = { page in
            callCount += 1
            if callCount == 1 {
                return TestFixtures.page(
                    [1, 2, 3].map { TestFixtures.movie(id: $0) },
                    page: page,
                    totalPages: page + 1,
                    totalResults: 4
                )
            }
            return TestFixtures.page(
                [TestFixtures.movie(id: 3), TestFixtures.movie(id: 4)],
                page: page,
                totalPages: page,
                totalResults: 4
            )
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.movies[2])

        #expect(presenter.movies.map(\.id) == [1, 2, 3, 4])
        #expect(presenter.footer == .end)
    }

    /// Cek gagal load more Search keluar error di footer, retry bisa balik normal.
    @Test func nextPageFailureShowsFooterErrorAndRetryRecovers() async {
        let service = MockMovieService()
        var callCount = 0
        service.exploreHandler = { page in
            callCount += 1
            if callCount == 1 {
                return TestFixtures.page(
                    [1, 2, 3, 4].map { TestFixtures.movie(id: $0) },
                    page: page,
                    totalPages: page + 1
                )
            }
            if callCount == 2 {
                throw APIError.status(500)
            }
            return TestFixtures.page([TestFixtures.movie(id: 5)], page: page, totalPages: page)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.movies[3])
        #expect(presenter.footer == .error(APIError.status(500).userMessage))

        await presenter.retryFooter()

        #expect(presenter.movies.map(\.id) == [1, 2, 3, 4, 5])
        #expect(presenter.footer == .end)
    }

    /// Cek refresh Search gagal tetep simpan movie lama + muncul banner.
    @Test func refreshFailureKeepsMoviesAndShowsBanner() async {
        let service = MockMovieService()
        service.exploreHandler = { page in
            TestFixtures.page([TestFixtures.movie(id: 1)], page: page, totalPages: page + 1)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        service.exploreHandler = { _ in throw APIError.transport(.notConnectedToInternet) }
        await presenter.refresh()

        #expect(presenter.state == .loaded)
        #expect(presenter.movies.map(\.id) == [1])
        #expect(presenter.banner == APIError.transport(.notConnectedToInternet).userMessage)
    }

    /// Cek tap movie hasil Search route ke MovieDetail.
    @Test func openMovieRoutesToDetail() async {
        let service = MockMovieService()
        service.exploreHandler = { page in
            TestFixtures.page([TestFixtures.movie(id: 7)], page: page, totalPages: page + 1)
        }
        let router = SpySearchRouter()
        let presenter = makePresenter(service: service, router: router)
        await presenter.onAppear()

        presenter.open(presenter.movies[0])

        #expect(router.shownMovie?.id == 7)
    }
}

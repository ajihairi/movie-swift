//
//  ReviewsPresenterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct ReviewsPresenterTests {
    private func makePresenter(service: MockMovieService) -> ReviewsPresenter {
        let interactor = ReviewsInteractor(service: service, movieID: 1)
        return ReviewsPresenter(movie: TestFixtures.movie(id: 1), interactor: interactor)
    }

    /// Cek buka screen Reviews load halaman pertama + info page.
    @Test func onAppearLoadsFirstPage() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in
            TestFixtures.page(
                [TestFixtures.review(id: "r1"), TestFixtures.review(id: "r2")],
                page: 1,
                totalPages: 2,
                totalResults: 8
            )
        }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .loaded)
        #expect(presenter.reviews.map(\.id) == ["r1", "r2"])
        #expect(presenter.footer == .none)
        #expect(presenter.pageInfo == "PAGE 1 OF 2")
        #expect(presenter.totalResults == 8)
    }

    /// Cek review kosong masuk state empty.
    @Test func firstPageWithNoReviewsShowsEmptyState() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in TestFixtures.page([], page: 1, totalPages: 1) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .empty)
        #expect(presenter.footer == .none)
    }

    /// Cek gagal load review pertama masuk state error.
    @Test func firstPageFailureShowsErrorState() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in throw APIError.status(500) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .error(APIError.status(500).userMessage))
    }

    /// Cek scroll deket bawah load halaman review berikutnya.
    @Test func nearBottomLoadsNextPage() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, page in
            if page == 1 {
                return TestFixtures.page(
                    (1...4).map { TestFixtures.review(id: "r\($0)") },
                    page: 1,
                    totalPages: 2
                )
            }
            return TestFixtures.page([TestFixtures.review(id: "r5")], page: 2, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.reviews[3])

        #expect(presenter.reviews.map(\.id) == ["r1", "r2", "r3", "r4", "r5"])
        #expect(presenter.footer == .end)
        #expect(presenter.pageInfo == "PAGE 2 OF 2")
    }

    /// Cek gagal load more review keluar error di footer, retry bisa balik normal.
    @Test func nextPageFailureShowsFooterErrorAndRetryRecovers() async {
        let service = MockMovieService()
        var shouldFailNextPage = true
        service.reviewsHandler = { _, page in
            if page == 1 {
                return TestFixtures.page(
                    (1...4).map { TestFixtures.review(id: "r\($0)") },
                    page: 1,
                    totalPages: 2
                )
            }
            if shouldFailNextPage {
                throw APIError.status(500)
            }
            return TestFixtures.page([TestFixtures.review(id: "r5")], page: 2, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        await presenter.onAppear(of: presenter.reviews[3])

        #expect(presenter.reviews.count == 4)
        #expect(presenter.footer == .error(APIError.status(500).userMessage))

        shouldFailNextPage = false
        await presenter.retryFooter()

        #expect(presenter.reviews.map(\.id) == ["r1", "r2", "r3", "r4", "r5"])
        #expect(presenter.footer == .end)
    }

    /// Cek refresh gagal tetep simpan review lama + muncul banner.
    @Test func refreshFailureKeepsReviewsAndShowsBanner() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in
            TestFixtures.page([TestFixtures.review(id: "r1")], page: 1, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        service.reviewsHandler = { _, _ in throw APIError.transport(.notConnectedToInternet) }
        await presenter.refresh()

        #expect(presenter.state == .loaded)
        #expect(presenter.reviews.map(\.id) == ["r1"])
        #expect(presenter.banner == APIError.transport(.notConnectedToInternet).userMessage)
    }

    /// Cek banner error bisa ditutup dan ilang.
    @Test func dismissBannerClearsIt() async {
        let service = MockMovieService()
        service.reviewsHandler = { _, _ in
            TestFixtures.page([TestFixtures.review(id: "r1")], page: 1, totalPages: 2)
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()
        service.reviewsHandler = { _, _ in throw APIError.status(500) }
        await presenter.refresh()

        presenter.dismissBanner()

        #expect(presenter.banner == nil)
    }
}

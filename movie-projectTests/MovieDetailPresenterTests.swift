//
//  MovieDetailPresenterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct MovieDetailPresenterTests {
    @MainActor
    private func makePresenter(
        service: MockMovieService,
        movie: MovieSummary = TestFixtures.movie(),
        router: SpyMovieDetailRouter? = nil
    ) -> MovieDetailPresenter {
        let interactor = MovieDetailInteractor(service: service)
        return MovieDetailPresenter(
            movie: movie,
            interactor: interactor,
            router: router ?? SpyMovieDetailRouter()
        )
    }

    /// Cek buka MovieDetail load detail, trailer, sama preview review.
    @Test func onAppearLoadsDetailTrailerAndReviews() async {
        let service = MockMovieService()
        let detail = TestFixtures.detail()
        let trailer = TestFixtures.trailer()
        service.detailHandler = { _ in detail }
        service.videosHandler = { _ in [trailer] }
        service.reviewsHandler = { _, _ in
            TestFixtures.page(
                [
                    TestFixtures.review(id: "r1"),
                    TestFixtures.review(id: "r2"),
                    TestFixtures.review(id: "r3"),
                    TestFixtures.review(id: "r4"),
                ],
                page: 1,
                totalPages: 2,
                totalResults: 10
            )
        }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.detailState == .loaded(detail))
        #expect(presenter.trailerState == .available(trailer))
        guard case .loaded(let preview) = presenter.reviewsState else {
            Issue.record("Expected loaded reviews preview")
            return
        }
        #expect(preview.reviews.map(\.id) == ["r1", "r2", "r3"])
        #expect(preview.total == 10)
        #expect(presenter.reviewTotalText == "10")
        #expect(presenter.title == detail.title)
        #expect(presenter.metaLine == "2024  •  2h 05m")
        #expect(presenter.genres == detail.genres)
    }

    /// Cek detail gagal tetep pake data summary, trailer + review jalan terus.
    @Test func detailFailureUsesSummaryFallback() async {
        let service = MockMovieService()
        service.detailHandler = { _ in throw APIError.status(500) }
        service.videosHandler = { _ in [TestFixtures.trailer()] }
        service.reviewsHandler = { _, _ in TestFixtures.page([TestFixtures.review()], page: 1, totalPages: 1) }
        let movie = TestFixtures.movie(
            title: "Summary Title",
            overview: "Summary overview",
            posterPath: "/summary-poster.jpg",
            backdropPath: "/summary-backdrop.jpg",
            releaseDate: "2020-01-01",
            voteAverage: 6.0,
            voteCount: 1500
        )
        let presenter = makePresenter(service: service, movie: movie)

        await presenter.onAppear()

        #expect(presenter.detailState == .failed(APIError.status(500).userMessage))
        #expect(presenter.title == "Summary Title")
        #expect(presenter.overview == "Summary overview")
        #expect(presenter.backdropURL == movie.backdropURL)
        #expect(presenter.yearText == "2020")
        #expect(presenter.runtimeText == nil)
        #expect(presenter.score == 6.0)
        #expect(presenter.filledStars == 3)
        #expect(presenter.votesText == "1,500 votes")
        #expect(presenter.statusText == "—")
        #expect(presenter.trailerState == .available(TestFixtures.trailer()))
    }

    /// Cek trailer kosong jadi unavailable, review kosong jadi empty.
    @Test func noTrailerMarksUnavailable() async {
        let service = MockMovieService()
        service.detailHandler = { _ in TestFixtures.detail() }
        service.videosHandler = { _ in [] }
        service.reviewsHandler = { _, _ in TestFixtures.page([], page: 1, totalPages: 1) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.trailerState == .unavailable)
        #expect(presenter.reviewsState == .empty)
        #expect(presenter.reviewTotalText == "—")
    }

    /// Cek jumlah bintang selalu di range 0 sampai 5.
    @Test func filledStarsStaysBetweenZeroAndFive() {
        let lowService = MockMovieService()
        let negativePresenter = makePresenter(
            service: lowService,
            movie: TestFixtures.movie(voteAverage: -2)
        )
        let zeroPresenter = makePresenter(
            service: lowService,
            movie: TestFixtures.movie(voteAverage: 0)
        )
        let highService = MockMovieService()
        let fullPresenter = makePresenter(
            service: highService,
            movie: TestFixtures.movie(voteAverage: 10)
        )
        let aboveMaxPresenter = makePresenter(
            service: highService,
            movie: TestFixtures.movie(voteAverage: 12)
        )

        #expect(negativePresenter.filledStars == 0)
        #expect(zeroPresenter.filledStars == 0)
        #expect(fullPresenter.filledStars == 5)
        #expect(aboveMaxPresenter.filledStars == 5)
    }

    /// Cek tombol synopsis buka tutup state expand.
    @Test func toggleSynopsisExpandsAndCollapses() {
        let service = MockMovieService()
        let movie = TestFixtures.movie(overview: String(repeating: "a", count: 230))
        let presenter = makePresenter(service: service, movie: movie)
        var changeCount = 0
        presenter.onChange = { changeCount += 1 }

        #expect(presenter.canExpandSynopsis)
        presenter.toggleSynopsis()
        #expect(presenter.isSynopsisExpanded)
        presenter.toggleSynopsis()
        #expect(!presenter.isSynopsisExpanded)
        #expect(changeCount == 2)
    }

    /// Cek refresh gagal sebagian tetep simpan konten lama + muncul banner.
    @Test func refreshFailureKeepsExistingContentAndShowsBanner() async {
        let service = MockMovieService()
        let detail = TestFixtures.detail()
        service.detailHandler = { _ in detail }
        service.videosHandler = { _ in [TestFixtures.trailer()] }
        service.reviewsHandler = { _, _ in TestFixtures.page([TestFixtures.review()], page: 1, totalPages: 1) }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        service.detailHandler = { _ in throw APIError.status(500) }
        await presenter.refresh()

        #expect(presenter.detailState == .loaded(detail))
        #expect(presenter.banner == APIError.status(500).userMessage)
        #expect(presenter.trailerState == .available(TestFixtures.trailer()))
    }

    /// Cek retry detail balikin state detail yang tadi gagal jadi loaded.
    @Test func retryDetailRecoversFromFailedState() async {
        let service = MockMovieService()
        service.detailHandler = { _ in throw APIError.status(500) }
        service.videosHandler = { _ in [] }
        service.reviewsHandler = { _, _ in TestFixtures.page([], page: 1, totalPages: 1) }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()
        #expect(presenter.detailState == .failed(APIError.status(500).userMessage))

        let detail = TestFixtures.detail()
        service.detailHandler = { _ in detail }
        await presenter.retryDetail()

        #expect(presenter.detailState == .loaded(detail))
    }

    /// Cek tombol reviews route ke screen Reviews.
    @Test func openReviewsRoutesToReviewsScreen() {
        let service = MockMovieService()
        let router = SpyMovieDetailRouter()
        let movie = TestFixtures.movie(id: 9)
        let presenter = makePresenter(service: service, movie: movie, router: router)

        presenter.openReviews()

        #expect(router.shownReviewsMovie?.id == 9)
    }
}

struct TrailerPickerTests {
    /// Cek picker pilih official trailer dulu.
    @Test func bestPrefersOfficialTrailer() {
        let teaser = TestFixtures.trailer(id: "t1", key: "teaser", type: "Teaser", official: true)
        let fanTrailer = TestFixtures.trailer(id: "t2", key: "fan", type: "Trailer", official: false)
        let officialTrailer = TestFixtures.trailer(id: "t3", key: "official", type: "Trailer", official: true)

        let best = TrailerPicker.best(from: [teaser, fanTrailer, officialTrailer])

        #expect(best?.key == "official")
    }

    /// Cek picker pilih trailer dibanding teaser.
    @Test func bestPrefersTrailerOverTeaser() {
        let officialTeaser = TestFixtures.trailer(id: "t1", key: "teaser", type: "Teaser", official: true)
        let trailer = TestFixtures.trailer(id: "t2", key: "trailer", type: "Trailer", official: false)

        let best = TrailerPicker.best(from: [officialTeaser, trailer])

        #expect(best?.key == "trailer")
    }

    /// Cek picker skip video yang bukan YouTube.
    @Test func bestIgnoresNonYouTubeVideos() {
        let vimeo = TestFixtures.trailer(id: "v1", key: "vimeo", site: "Vimeo")
        let youtube = TestFixtures.trailer(id: "v2", key: "yt", site: "YouTube")

        #expect(TrailerPicker.best(from: [vimeo]) == nil)
        #expect(TrailerPicker.best(from: [vimeo, youtube])?.key == "yt")
    }

    /// Cek picker balikin nil kalo list video kosong.
    @Test func bestReturnsNilForEmptyList() {
        #expect(TrailerPicker.best(from: []) == nil)
    }
}

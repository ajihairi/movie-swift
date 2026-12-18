//
//  GenresPresenterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct GenresPresenterTests {
    @MainActor
    private func makePresenter(
        service: MockMovieService,
        router: SpyGenresRouter? = nil
    ) -> GenresPresenter {
        let interactor = GenresInteractor(service: service)
        return GenresPresenter(interactor: interactor, router: router ?? SpyGenresRouter())
    }

    /// Cek buka screen Genres memuat list genre ke state loaded.
    @Test func onAppearLoadsGenresIntoLoadedState() async {
        let service = MockMovieService()
        service.genresHandler = { _ in
            [TestFixtures.genre(id: 28, name: "Action"), TestFixtures.genre(id: 35, name: "Comedy")]
        }
        let presenter = makePresenter(service: service)
        var changeCount = 0
        presenter.onChange = { changeCount += 1 }

        await presenter.onAppear()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(cells.map(\.name) == ["Action", "Comedy"])
        #expect(presenter.categoryLabel == "2 Kategori")
        #expect(changeCount > 0)
    }

    /// Cek list genre kosong masuk state empty.
    @Test func onAppearWithNoGenresShowsEmptyState() async {
        let service = MockMovieService()
        service.genresHandler = { _ in [] }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .empty)
    }

    /// Cek gagal load pertama masuk state error.
    @Test func onAppearFailureShowsErrorState() async {
        let service = MockMovieService()
        service.genresHandler = { _ in throw APIError.status(500) }
        let presenter = makePresenter(service: service)

        await presenter.onAppear()

        #expect(presenter.state == .error(APIError.status(500).userMessage))
    }

    /// Cek refresh gagal tetap simpan genre lama dan tampil banner.
    @Test func refreshFailureKeepsLoadedGenresAndShowsBanner() async {
        let service = MockMovieService()
        service.genresHandler = { _ in [TestFixtures.genre(id: 28, name: "Action")] }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        service.genresHandler = { _ in throw APIError.transport(.notConnectedToInternet) }
        await presenter.refresh()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state to stay")
            return
        }
        #expect(cells.map(\.name) == ["Action"])
        #expect(presenter.banner == APIError.transport(.notConnectedToInternet).userMessage)
    }

    /// Cek ganti sort Z-A ngurutin ulang genre yang sudah loaded.
    @Test func applySortReordersLoadedGenres() async {
        let service = MockMovieService()
        service.genresHandler = { _ in
            [
                TestFixtures.genre(id: 1, name: "Action"),
                TestFixtures.genre(id: 2, name: "Comedy"),
                TestFixtures.genre(id: 3, name: "Drama"),
            ]
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        presenter.applySort(.descending)

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(presenter.sortOption == .descending)
        #expect(cells.map(\.name) == ["Drama", "Comedy", "Action"])
    }

    /// Cek reset balikin view mode grid dan sort A-Z.
    @Test func resetFiltersRestoresGridAndAscendingSort() async {
        let service = MockMovieService()
        service.genresHandler = { _ in
            [
                TestFixtures.genre(id: 1, name: "Action"),
                TestFixtures.genre(id: 2, name: "Comedy"),
            ]
        }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()
        presenter.applyViewMode(.list)
        presenter.applySort(.descending)

        presenter.resetFilters()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(presenter.viewMode == .grid)
        #expect(presenter.sortOption == .ascending)
        #expect(cells.map(\.name) == ["Action", "Comedy"])
    }

    /// Cek featured image cell di-load lazy ke state loaded.
    @Test func onAppearCellLoadsFeaturedBackdropImage() async {
        let service = MockMovieService()
        service.genresHandler = { _ in [TestFixtures.genre(id: 28, name: "Action")] }
        service.featuredHandler = { _ in TestFixtures.movie(backdropPath: "/action.jpg") }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        await presenter.onAppear(of: cells[0])

        guard case .loaded(let updatedCells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        #expect(updatedCells[0].featuredImageURL == URL(string: AppConfig.backdropBaseURL + "/action.jpg"))
        #expect(service.requestedFeaturedGenreIDs == [28])
    }

    /// Cek featured image gagal tidak merusak state loaded.
    @Test func featuredImageFailureKeepsLoadedState() async {
        let service = MockMovieService()
        service.genresHandler = { _ in [TestFixtures.genre(id: 28, name: "Action")] }
        service.featuredHandler = { _ in throw APIError.status(500) }
        let presenter = makePresenter(service: service)
        await presenter.onAppear()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        await presenter.onAppear(of: cells[0])

        guard case .loaded(let updatedCells) = presenter.state else {
            Issue.record("Expected loaded state to stay")
            return
        }
        #expect(updatedCells[0].featuredImageURL == nil)
    }

    /// Cek buka genre route ke Movies sambil bawa semua genre.
    @Test func openCellRoutesToMoviesWithAllGenres() async {
        let service = MockMovieService()
        service.genresHandler = { _ in
            [
                TestFixtures.genre(id: 28, name: "Action"),
                TestFixtures.genre(id: 35, name: "Comedy"),
            ]
        }
        let router = SpyGenresRouter()
        let presenter = makePresenter(service: service, router: router)
        await presenter.onAppear()

        guard case .loaded(let cells) = presenter.state else {
            Issue.record("Expected loaded state")
            return
        }
        presenter.open(cells[0])

        #expect(router.shownGenre?.id == 28)
        #expect(router.shownAllGenres.map(\.id) == [28, 35])
    }
}

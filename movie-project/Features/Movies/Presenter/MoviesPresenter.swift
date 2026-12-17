//
//  MoviesPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class MoviesPresenter {
    private(set) var state: MoviesViewState = .loading
    private(set) var movies: [MovieSummary] = []
    private(set) var footer: MoviesFooter = .none
    private(set) var pageInfo: String?
    private(set) var totalResults = 0
    private(set) var sort: MovieSort = .popular
    private(set) var selectedGenre: Genre
    private(set) var allGenres: [Genre]
    private(set) var banner: String?

    var onChange: (() -> Void)?

    private let interactor: MoviesInteractor
    private let router: MoviesRouting
    private var didLoad = false
    private var loadToken = 0
    private var isLoadingMore = false

    init(
        interactor: MoviesInteractor,
        router: MoviesRouting,
        genre: Genre,
        allGenres: [Genre]
    ) {
        self.interactor = interactor
        self.router = router
        self.selectedGenre = genre
        self.allGenres = allGenres
    }

    func onAppear() async {
        guard !didLoad else { return }
        didLoad = true
        await loadFirstPage(showLoading: true)
    }

    func retry() async {
        await loadFirstPage(showLoading: true)
    }

    func refresh() async {
        guard state != .loading else { return }
        await loadFirstPage(showLoading: false)
    }

    func selectGenre(_ genre: Genre) async {
        guard genre.id != selectedGenre.id else { return }
        selectedGenre = genre
        interactor.configure(genreID: genre.id)
        await loadFirstPage(showLoading: true)
    }

    func selectSort(_ newSort: MovieSort) async {
        guard newSort != sort else { return }
        sort = newSort
        interactor.configure(sort: newSort)
        await loadFirstPage(showLoading: true)
    }

    func onAppear(of movie: MovieSummary) async {
        guard let index = movies.firstIndex(where: { $0.id == movie.id }) else { return }
        guard index >= movies.count - 3 else { return }
        await loadMore()
    }

    func retryFooter() async {
        footer = .none
        await loadMore()
    }

    func dismissBanner() {
        banner = nil
        onChange?()
    }

    func open(_ movie: MovieSummary) {
        router.showDetail(movie)
    }

    private func loadFirstPage(showLoading: Bool) async {
        loadToken += 1
        let token = loadToken

        if showLoading {
            state = .loading
            movies = []
            footer = .none
            pageInfo = nil
            totalResults = 0
            banner = nil
            onChange?()
        }

        do {
            let batch = try await interactor.loadFirstPage()
            guard token == loadToken else { return }
            applyFirstPage(batch)
            banner = nil
            onChange?()
        } catch is CancellationError {
            return
        } catch {
            guard token == loadToken else { return }
            let message = message(for: error)
            if movies.isEmpty {
                state = .error(message)
            } else {
                banner = message
            }
            onChange?()
        }
    }

    private func applyFirstPage(_ batch: MoviesBatch) {
        movies = batch.movies
        totalResults = batch.totalResults
        state = movies.isEmpty ? .empty : .loaded
        footer = movies.isEmpty ? .none : (batch.hasMore ? .none : .end)
        pageInfo = TextFormatting.page(batch.page, of: batch.totalPages)
    }

    private func loadMore() async {
        guard !isLoadingMore, interactor.hasMore, state == .loaded else { return }
        isLoadingMore = true
        footer = .loading
        onChange?()
        let token = loadToken
        defer { isLoadingMore = false }

        do {
            let batch = try await interactor.loadNextPage()
            guard token == loadToken else { return }
            movies.append(contentsOf: batch.movies)
            totalResults = max(totalResults, batch.totalResults)
            pageInfo = TextFormatting.page(batch.page, of: batch.totalPages)
            footer = (batch.movies.isEmpty || !batch.hasMore) ? .end : .none
            onChange?()
        } catch is CancellationError {
            guard token == loadToken else { return }
            footer = .none
            onChange?()
        } catch {
            guard token == loadToken else { return }
            footer = .error(message(for: error))
            onChange?()
        }
    }

    private func message(for error: Error) -> String {
        (error as? APIError)?.userMessage ?? "Something went wrong loading this genre."
    }
}

// MARK: - Builder

enum MoviesBuilder {
    @MainActor
    static func build(
        container: AppContainer,
        genre: Genre,
        allGenres: [Genre]
    ) -> MoviesVC {
        let interactor = MoviesInteractor(service: container.service, genreID: genre.id)
        let presenter = MoviesPresenter(
            interactor: interactor,
            router: container.router,
            genre: genre,
            allGenres: allGenres
        )
        return MoviesVC(
            presenter: presenter,
            onBack: { [weak container] in container?.router.pop() }
        )
    }
}

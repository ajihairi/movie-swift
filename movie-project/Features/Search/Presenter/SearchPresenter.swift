//
//  SearchPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Combine
import SwiftUI

@MainActor
final class SearchPresenter: ObservableObject {
    @Published private(set) var state: SearchViewState = .loading
    @Published private(set) var movies: [MovieSummary] = []
    @Published private(set) var footer: SearchFooter = .none
    @Published private(set) var banner: String?
    @Published private(set) var query = ""

    private let interactor: SearchInteractor
    private let router: SearchRouting
    private var appliedMode: SearchMode = .explore
    private var didLoad = false
    private var isLoading = false

    init(interactor: SearchInteractor, router: SearchRouting) {
        self.interactor = interactor
        self.router = router
    }

    func onAppear() async {
        guard !didLoad else { return }
        didLoad = true
        await loadFirstPage(mode: appliedMode, showLoading: true)
    }

    func updateQuery(_ value: String) {
        query = value
    }

    func submitSearch() async {
        guard !isLoading else { return }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let mode: SearchMode = trimmed.isEmpty ? .explore : .keyword(trimmed)
        query = trimmed
        appliedMode = mode
        await loadFirstPage(mode: mode, showLoading: true)
    }

    func retry() async {
        await loadFirstPage(mode: appliedMode, showLoading: true)
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let batch = try await interactor.loadFirstPage(mode: appliedMode)
            applyFirstPage(batch)
            banner = nil
        } catch {
            banner = message(for: error)
        }
    }

    func onAppear(of movie: MovieSummary) async {
        guard let index = movies.firstIndex(where: { $0.id == movie.id }) else { return }
        guard index >= movies.count - 4 else { return }
        await loadMore()
    }

    func retryFooter() async {
        footer = .none
        await loadMore()
    }

    func dismissBanner() {
        banner = nil
    }

    func open(_ movie: MovieSummary) {
        router.showDetail(movie)
    }

    private func loadFirstPage(mode: SearchMode, showLoading: Bool) async {
        guard !isLoading else { return }
        isLoading = true

        if showLoading {
            state = .loading
            movies = []
        }
        footer = .none
        banner = nil
        defer { isLoading = false }

        do {
            let batch = try await interactor.loadFirstPage(mode: mode)
            applyFirstPage(batch)
        } catch {
            let message = message(for: error)
            if movies.isEmpty {
                state = .error(message)
            } else {
                banner = message
            }
        }
    }

    private func applyFirstPage(_ batch: SearchBatch) {
        movies = batch.movies
        state = movies.isEmpty ? .empty : .loaded
        footer = movies.isEmpty ? .none : (batch.hasMore ? .none : .end)
    }

    private func loadMore() async {
        guard !isLoading, interactor.hasMore, state == .loaded else { return }
        isLoading = true
        footer = .loading
        defer { isLoading = false }

        do {
            let batch = try await interactor.loadNextPage()
            movies.append(contentsOf: batch.movies)
            footer = (batch.movies.isEmpty || !batch.hasMore) ? .end : .none
        } catch {
            footer = .error(message(for: error))
        }
    }

    private func message(for error: Error) -> String {
        (error as? APIError)?.userMessage ?? "error somethign."
    }
}

// MARK: - Builder

enum SearchBuilder {
    @MainActor
    static func build(container: AppContainer) -> some View {
        let interactor = SearchInteractor(service: container.service)
        let presenter = SearchPresenter(interactor: interactor, router: container.router)
        return SearchView(presenter: presenter)
    }
}

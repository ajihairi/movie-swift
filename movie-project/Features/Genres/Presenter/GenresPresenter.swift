//
//  GenresPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class GenresPresenter {
    private(set) var state: GenresViewState = .loading
    private(set) var banner: String?
    private(set) var viewMode: GenreViewMode = .grid
    private(set) var sortOption: GenreSortOption = .ascending

    var onChange: (() -> Void)?

    private let interactor: GenresInteractor
    private let router: GenresRouting
    private var didLoad = false
    private var featuredRequested = Set<Int>()

    init(interactor: GenresInteractor, router: GenresRouting) {
        self.interactor = interactor
        self.router = router
    }

    var categoryLabel: String? {
        guard case .loaded(let cells) = state else { return nil }
        return "\(cells.count) Kategori"
    }

    func onAppear() async {
        guard !didLoad else { return }
        didLoad = true
        await load(showLoading: true)
    }

    func retry() async {
        await load(showLoading: true)
    }

    func refresh() async {
        await load(showLoading: false)
    }

    /// Lazy fetch featured movie image per genre untuk background cell/row.
    func onAppear(of cell: GenreCell) async {
        guard case .loaded(let cells) = state,
              let index = cells.firstIndex(where: { $0.id == cell.id }),
              cells[index].featuredImageURL == nil,
              !featuredRequested.contains(cell.id) else { return }

        featuredRequested.insert(cell.id)

        do {
            let url = try await interactor.loadFeaturedImage(genreID: cell.id)
            guard let url,
                  case .loaded(var updated) = state,
                  let currentIndex = updated.firstIndex(where: { $0.id == cell.id }) else { return }
            updated[currentIndex].featuredImageURL = url
            state = .loaded(updated)
            onChange?()
        } catch {
            // Background featured image supplementary; kalau gagal tetap pakai fallback color.
        }
    }

    func dismissBanner() {
        banner = nil
        onChange?()
    }

    func open(_ cell: GenreCell) {
        guard case .loaded(let cells) = state else { return }
        let allGenres = cells.map { Genre(id: $0.id, name: $0.name) }
        let genre = allGenres.first(where: { $0.id == cell.id }) ?? Genre(id: cell.id, name: cell.name)
        router.showMovies(genre: genre, allGenres: allGenres)
    }

    func applyViewMode(_ mode: GenreViewMode) {
        viewMode = mode
        onChange?()
    }

    func applySort(_ option: GenreSortOption) {
        sortOption = option
        if case .loaded(let cells) = state {
            state = .loaded(sorted(cells))
        }
        onChange?()
    }

    func resetFilters() {
        viewMode = .grid
        sortOption = .ascending
        if case .loaded(let cells) = state {
            state = .loaded(sorted(cells))
        }
        onChange?()
    }

    private func sorted(_ cells: [GenreCell]) -> [GenreCell] {
        switch sortOption {
        case .ascending:
            cells.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .descending:
            cells.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedDescending }
        }
    }

    private func load(showLoading: Bool) async {
        let hadContent: Bool
        if case .loaded = state {
            hadContent = true
        } else {
            hadContent = false
        }

        if showLoading || !hadContent {
            state = .loading
            banner = nil
            onChange?()
        }

        do {
            let fetched = try await interactor.loadGenres(sort: sortOption)
            let cells = fetched.map { GenreCell(id: $0.id, name: $0.name) }
            featuredRequested.removeAll()
            state = cells.isEmpty ? .empty : .loaded(sorted(cells))
            banner = nil
            onChange?()
        } catch {
            let message = (error as? APIError)?.userMessage ?? "gagal loading genre"
            print("gaga fetch genrel :", error)
            if hadContent {
                banner = message
            } else {
                state = .error(message)
            }
            onChange?()
        }
    }
}

// MARK: - Builder

enum GenresBuilder {
    @MainActor
    static func build(container: AppContainer) -> GenresVC {
        let interactor = GenresInteractor(service: container.service)
        let presenter = GenresPresenter(interactor: interactor, router: container.router)
        return GenresVC(presenter: presenter)
    }
}

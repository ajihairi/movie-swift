//
//  GenresPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Combine
import SwiftUI

@MainActor
final class GenresPresenter: ObservableObject {
    @Published private(set) var state: GenresViewState = .loading
    @Published private(set) var banner: String?

    private let interactor: GenresInteractor
    private var didLoad = false

    init(interactor: GenresInteractor) {
        self.interactor = interactor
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

    func dismissBanner() {
        banner = nil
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
        }

        do {
            let fetched = try await interactor.loadGenres()
            state = fetched.isEmpty ? .empty : .loaded(fetched.map { GenreCell(id: $0.id, name: $0.name) })
            banner = nil
        } catch {
            let message = (error as? APIError)?.userMessage ?? "gagal loading genre"
            print("gaga fetch genrel :", error)
            if hadContent {
                banner = message
            } else {
                state = .error(message)
            }
        }
    }
}

// MARK: - Builder

enum GenresBuilder {
    @MainActor
    static func build(container: AppContainer) -> some View {
        let interactor = GenresInteractor(service: container.service)
        let presenter = GenresPresenter(interactor: interactor)
        return GenresView(presenter: presenter)
    }
}

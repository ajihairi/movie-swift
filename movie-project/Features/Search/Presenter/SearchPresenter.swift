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
    @Published private(set) var state: SearchViewState = .empty

    private let interactor: SearchInteractor

    init(interactor: SearchInteractor) {
        self.interactor = interactor
    }

    func refresh() async {}
}

// MARK: - Builder

enum SearchBuilder {
    @MainActor
    static func build(container: AppContainer) -> some View {
        let interactor = SearchInteractor()
        let presenter = SearchPresenter(interactor: interactor)
        return SearchView(presenter: presenter)
    }
}

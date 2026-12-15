//
//  GenresViewState.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum GenresViewState: Equatable {
    case loading
    case loaded([GenreCell])
    case empty
    case error(String)
}

nonisolated enum GenreViewMode: String, CaseIterable, Identifiable, Hashable, Sendable {
    case grid
    case list

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grid: "Grid"
        case .list: "List"
        }
    }

    var symbol: String {
        switch self {
        case .grid: "square.grid.2x2"
        case .list: "list.bullet"
        }
    }
}

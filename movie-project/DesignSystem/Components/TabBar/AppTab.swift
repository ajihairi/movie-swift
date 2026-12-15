//
//  AppTab.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum AppTab: String, CaseIterable, Identifiable, Hashable, Sendable {
    case genres
    case search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .genres: "Genres"
        case .search: "Search"
        }
    }

    var systemImage: String {
        switch self {
        case .genres: "square.grid.2x2"
        case .search: "magnifyingglass"
        }
    }
}

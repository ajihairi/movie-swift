//
//  GenresEntity.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated struct Genre: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}

nonisolated struct GenreResponse: Decodable, Sendable {
    let genres: [Genre]
}

nonisolated enum GenreSortOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case ascending
    case descending

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ascending: "A-Z"
        case .descending: "Z-A"
        }
    }

    var queryValue: String {
        switch self {
        case .ascending: "name.asc"
        case .descending: "name.desc"
        }
    }
}

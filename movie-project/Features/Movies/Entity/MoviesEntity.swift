//
//  MoviesEntity.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum MovieSort: String, CaseIterable, Identifiable, Hashable, Sendable {
    case popular
    case topRated
    case newest

    var id: String { rawValue }

    var title: String {
        switch self {
        case .popular: "Most Popular"
        case .topRated: "Top Rated"
        case .newest: "Newest"
        }
    }

    var queryValue: String {
        switch self {
        case .popular: "popularity.desc"
        case .topRated: "vote_average.desc"
        case .newest: "primary_release_date.desc"
        }
    }
}

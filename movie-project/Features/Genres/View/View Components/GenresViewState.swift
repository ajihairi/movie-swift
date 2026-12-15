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

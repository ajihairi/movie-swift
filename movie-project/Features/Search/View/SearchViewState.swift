//
//  SearchViewState.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum SearchViewState: Equatable {
    case loading
    case loaded
    case empty
    case error(String)
}

nonisolated enum SearchFooter: Equatable {
    case none
    case loading
    case error(String)
    case end
}

//
//  SearchEntity.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum SearchMode: Equatable, Sendable {
    case explore
    case keyword(String)
}

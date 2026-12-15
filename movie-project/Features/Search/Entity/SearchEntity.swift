//
//  SearchEntity.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

// biar ga kebawa ke @MainActor, aman di service/bg aliasss ui agnostik 
nonisolated enum SearchMode: Equatable, Sendable {
    case explore
    case keyword(String)
}

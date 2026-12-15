//
//  Genre.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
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

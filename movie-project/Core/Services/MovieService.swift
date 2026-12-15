//
//  MovieService.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

protocol MovieServiceProtocol: Sendable {
    func genres(sort: GenreSortOption) async throws -> [Genre]
}

struct MovieService: MovieServiceProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol = APIClient()) {
        self.client = client
    }

    func genres(sort: GenreSortOption) async throws -> [Genre] {
        let response: GenreResponse = try await client.get(.genres(sort: sort))
        return response.genres
    }
}

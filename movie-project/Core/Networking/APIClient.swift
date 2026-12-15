//
//  APIClient.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

protocol APIClientProtocol: Sendable {
    func get<T: Decodable & Sendable>(_ endpoint: APIEndpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let apiKey: String?

    init(session: URLSession = .shared, apiKey: String? = AppConfig.apiKey) {
        self.session = session
        self.apiKey = apiKey
    }

    func get<T: Decodable & Sendable>(_ endpoint: APIEndpoint) async throws -> T {
        guard let apiKey, !apiKey.isEmpty else { throw APIError.missingKey }
        guard let url = endpoint.url(apiKey: apiKey) else { throw APIError.invalidURL }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            throw APIError.transport(error.code)
        } catch {
            throw APIError.transport(.unknown)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.status(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}

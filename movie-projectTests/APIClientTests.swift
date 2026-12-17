//
//  APIClientTests.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

@Suite(.serialized)
struct APIClientTests {
    private func makeClient(apiKey: String? = "test-key") -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        let session = URLSession(configuration: configuration)
        return APIClient(session: session, apiKey: apiKey)
    }

    private func response(
        statusCode: Int,
        url: URL = URL(string: "https://api.themoviedb.org/3/genre/movie/list")!
    ) -> HTTPURLResponse {
        HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    private func loadGenres(with client: APIClient) async throws -> GenreResponse {
        try await client.get(.genres(sort: .ascending))
    }

    @Test func decodesGenresSuccess() async throws {
        StubURLProtocol.requestHandler = { request in
            let data = Data(#"{"genres":[{"id":28,"name":"Action"}]}"#.utf8)
            return (self.response(statusCode: 200, url: request.url!), data)
        }

        let response = try await loadGenres(with: makeClient())

        #expect(response.genres.count == 1)
        #expect(response.genres.first?.id == 28)
        #expect(response.genres.first?.name == "Action")
    }

    @Test func throwsStatus401() async {
        StubURLProtocol.requestHandler = { request in
            (self.response(statusCode: 401, url: request.url!), Data())
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected status 401 error")
        } catch let error as APIError {
            #expect(error == .status(401))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func throwsStatus404() async {
        StubURLProtocol.requestHandler = { request in
            (self.response(statusCode: 404, url: request.url!), Data())
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected status 404 error")
        } catch let error as APIError {
            #expect(error == .status(404))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func throwsStatus429() async {
        StubURLProtocol.requestHandler = { request in
            (self.response(statusCode: 429, url: request.url!), Data())
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected status 429 error")
        } catch let error as APIError {
            #expect(error == .status(429))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func throwsStatus500() async {
        StubURLProtocol.requestHandler = { request in
            (self.response(statusCode: 500, url: request.url!), Data())
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected status 500 error")
        } catch let error as APIError {
            #expect(error == .status(500))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func throwsDecodingErrorOnMalformedBody() async {
        StubURLProtocol.requestHandler = { request in
            (self.response(statusCode: 200, url: request.url!), Data("not-json".utf8))
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected decoding error")
        } catch let error as APIError {
            #expect(error == .decoding)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func mapsOfflineTransportError() async {
        StubURLProtocol.requestHandler = { _ in
            throw URLError(.notConnectedToInternet)
        }

        do {
            _ = try await loadGenres(with: makeClient())
            Issue.record("Expected transport error")
        } catch let error as APIError {
            #expect(error == .transport(.notConnectedToInternet))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func missingKeyThrowsWithoutNetworkCall() async {
        var requestCount = 0
        StubURLProtocol.requestHandler = { request in
            requestCount += 1
            return (self.response(statusCode: 200, url: request.url!), Data(#"{"genres":[]}"#.utf8))
        }

        do {
            _ = try await loadGenres(with: makeClient(apiKey: nil))
            Issue.record("Expected missing key error")
        } catch let error as APIError {
            #expect(error == .missingKey)
            #expect(requestCount == 0)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func errorMessagesAreActionable() {
        #expect(APIError.missingKey.userMessage.contains("API key"))
        #expect(APIError.transport(.notConnectedToInternet).userMessage.contains("internet"))
        #expect(APIError.transport(.timedOut).userMessage.contains("timeout"))
        #expect(APIError.status(500).userMessage.contains("500"))
        #expect(APIError.status(404).userMessage.contains("not found"))
        #expect(!APIError.decoding.userMessage.isEmpty)
    }
}

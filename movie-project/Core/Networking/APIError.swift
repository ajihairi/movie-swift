//
//  APIError.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

enum APIError: Error, Equatable, LocalizedError {
    case missingKey
    case invalidURL
    case invalidResponse
    case decoding
    case transport(URLError.Code)
    case status(Int)

    var errorDescription: String? { userMessage }

    var userMessage: String {
        switch self {
        case .missingKey:
            "Error API key found. update in TMDB_API_KEY"
        case .invalidURL:
            "invalid url"
        case .invalidResponse:
            "invalid response"
        case .decoding:
            "error decoding"
        case .transport(let code):
            switch code {
            case .notConnectedToInternet, .networkConnectionLost:
                "no internet connection"
            case .timedOut:
                "request timeout"
            case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                "connecting failed"
            default:
                "Connection problem. Try again."
            }
        case .status(let code):
            switch code {
            case 401:
                "access denied."
            case 404:
                "not found."
            default:
                "TMDB returned an error (\(code))."
            }
        }
    }
}

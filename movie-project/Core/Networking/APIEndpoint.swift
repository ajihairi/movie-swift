//
//  APIEndpoint.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

enum APIEndpoint {
    case genres(sort: GenreSortOption)

    var path: String {
        switch self {
        case .genres:
            "/genre/movie/list"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .genres(let sort):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "sort_by", value: sort.queryValue)
            ]
        }
    }

    func url(apiKey: String) -> URL? {
        var components = URLComponents(string: AppConfig.apiBaseURL + path)
        components?.queryItems = [URLQueryItem(name: "api_key", value: apiKey)] + queryItems
        return components?.url
    }
}

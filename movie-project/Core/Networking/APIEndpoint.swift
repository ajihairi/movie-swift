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
    case exploreMovies(page: Int)
    case searchMovies(query: String, page: Int)
    case movies(genreID: Int, sort: MovieSort, page: Int)
    case detail(id: Int)
    case videos(id: Int)
    case reviews(id: Int, page: Int)
    /// Featured movie per genre: ambil movie populer pertama dari genre untuk background image cell/row Genres.
    case featuredMovie(genreID: Int)

    var path: String {
        switch self {
        case .genres:
            "/genre/movie/list"
        case .exploreMovies, .movies, .featuredMovie:
            "/discover/movie"
        case .searchMovies:
            "/search/movie"
        case .detail(let id):
            "/movie/\(id)"
        case .videos(let id):
            "/movie/\(id)/videos"
        case .reviews(let id, _):
            "/movie/\(id)/reviews"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .genres(let sort):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "sort_by", value: sort.queryValue)
            ]
        case .exploreMovies(let page):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "sort_by", value: "popularity.desc"),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        case .searchMovies(let query, let page):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        case .movies(let genreID, let sort, let page):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "with_genres", value: "\(genreID)"),
                URLQueryItem(name: "sort_by", value: sort.queryValue),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        case .detail, .videos:
            [
                URLQueryItem(name: "language", value: "en-US")
            ]
        case .reviews(_, let page):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        case .featuredMovie(let genreID):
            [
                URLQueryItem(name: "language", value: "en-US"),
                URLQueryItem(name: "with_genres", value: "\(genreID)"),
                URLQueryItem(name: "sort_by", value: "popularity.desc"),
                URLQueryItem(name: "include_adult", value: "false"),
                URLQueryItem(name: "page", value: "1")
            ]
        }
    }

    func url(apiKey: String) -> URL? {
        var components = URLComponents(string: AppConfig.apiBaseURL + path)
        components?.queryItems = [URLQueryItem(name: "api_key", value: apiKey)] + queryItems
        return components?.url
    }
}

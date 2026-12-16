//
//  MovieDetailEntity.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated struct MovieDetail: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?
    let voteAverage: Double
    let voteCount: Int
    let status: String?
    let genres: [Genre]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case tagline
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case runtime
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case status
        case genres
    }

    var posterURL: URL? {
        guard let posterPath, !posterPath.isEmpty else { return nil }
        return URL(string: AppConfig.imageBaseURL + posterPath)
    }

    var backdropURL: URL? {
        guard let backdropPath, !backdropPath.isEmpty else { return nil }
        return URL(string: AppConfig.backdropBaseURL + backdropPath)
    }
}

nonisolated struct Trailer: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool

    var isYouTube: Bool { site.caseInsensitiveCompare("YouTube") == .orderedSame }

    var thumbnailURL: URL? {
        guard isYouTube, !key.isEmpty else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(key)/hqdefault.jpg")
    }

    var embedURL: URL? {
        guard isYouTube, !key.isEmpty else { return nil }
        return URL(string: "https://www.youtube-nocookie.com/embed/\(key)?playsinline=1&rel=0")
    }

    var watchURL: URL? {
        guard isYouTube, !key.isEmpty else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
}

nonisolated struct VideosResponse: Decodable, Sendable {
    let results: [Trailer]
}

nonisolated enum TrailerPicker {
    /// Official trailers first, then any trailer, then teasers, then anything on YouTube.
    static func best(from videos: [Trailer]) -> Trailer? {
        let playable = videos.filter { $0.isYouTube && !$0.key.isEmpty }
        guard !playable.isEmpty else { return nil }

        func rank(_ trailer: Trailer) -> Int {
            let isTrailer = trailer.type.caseInsensitiveCompare("Trailer") == .orderedSame
            let isTeaser = trailer.type.caseInsensitiveCompare("Teaser") == .orderedSame
            switch (trailer.official, isTrailer, isTeaser) {
            case (true, true, _): return 0
            case (false, true, _): return 1
            case (true, false, true): return 2
            case (false, false, true): return 3
            case (true, false, false): return 4
            default: return 5
            }
        }

        return playable.min { rank($0) < rank($1) }
    }
}

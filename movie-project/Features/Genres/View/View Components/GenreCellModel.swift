//
//  GenreCellModel.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//

import Foundation

nonisolated struct GenreCell: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    var featuredImageURL: URL? = nil

    var technicalLabel: String { "tmdb_id: \(id)" }

    var symbol: String {
        switch name.lowercased() {
        case "action": "bolt.fill"
        case "adventure": "map.fill"
        case "animation": "sparkles"
        case "comedy": "face.smiling"
        case "crime": "lock.shield.fill"
        case "documentary": "doc.text.fill"
        case "drama": "theatermasks.fill"
        case "family": "figure.2.and.child.holdinghands"
        case "fantasy": "wand.and.stars"
        case "history": "building.columns.fill"
        case "horror": "moon.stars.fill"
        case "music": "music.note"
        case "mystery": "magnifyingglass"
        case "romance": "heart.fill"
        case "science fiction": "atom"
        case "tv movie": "tv.fill"
        case "thriller": "waveform.path.ecg"
        case "war": "shield.lefthalf.filled"
        case "western": "sun.horizon.fill"
        default: "film"
        }
    }
}

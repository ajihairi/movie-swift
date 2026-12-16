//
//  ReviewsEntity.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated struct Review: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let author: String
    let content: String
    let createdAt: String?
    let authorDetails: AuthorDetails?

    struct AuthorDetails: Decodable, Hashable, Sendable {
        let name: String?
        let username: String?
        let rating: Double?

        enum CodingKeys: String, CodingKey {
            case name
            case username
            case rating
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case author
        case content
        case createdAt = "created_at"
        case authorDetails = "author_details"
    }

    var displayName: String {
        let candidates = [authorDetails?.name, authorDetails?.username, author]
        return candidates.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty } ?? "TMDB member"
    }

    var rating: Double? { authorDetails?.rating }

    /// TMDB review bodies are HTML fragments. Render readable text, not markup.
    var plainContent: String {
        var text = content
        text = text.replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "</p>", with: "\n\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)

        let entities = [
            "&amp;": "&", "&quot;": "\"", "&#39;": "'", "&apos;": "'",
            "&lt;": "<", "&gt;": ">", "&nbsp;": " "
        ]
        for (entity, replacement) in entities {
            text = text.replacingOccurrences(of: entity, with: replacement)
        }

        text = text.replacingOccurrences(of: "[ \\t]+\\n", with: "\n", options: .regularExpression)
        text = text.replacingOccurrences(of: "\\n{3,}", with: "\n\n", options: .regularExpression)
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

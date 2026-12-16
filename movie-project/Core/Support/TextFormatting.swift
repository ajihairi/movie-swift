//
//  TextFormatting.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

nonisolated enum TextFormatting {
    static func rating(_ value: Double) -> String {
        String(format: "%.1f", value)
    }

    static func year(_ date: String?) -> String {
        guard let date, date.count >= 4 else { return "—" }
        return String(date.prefix(4))
    }

    static func compactCount(_ count: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: count)) ?? "\(count)"
    }

    static func page(_ page: Int, of total: Int) -> String? {
        guard page > 0, total > 0 else { return nil }
        return "PAGE \(page) OF \(total)"
    }

    static func runtime(_ minutes: Int?) -> String? {
        guard let minutes, minutes > 0 else { return nil }
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours == 0 { return "\(remainder)m" }
        return String(format: "%dh %02dm", hours, remainder)
    }

    static func voteCount(_ count: Int) -> String {
        "\(compactCount(count)) votes"
    }

    static func reviewRating(_ value: Double?) -> String? {
        guard let value else { return nil }
        return "\(Int(value.rounded()))/10"
    }

    static func date(_ iso: String?) -> String? {
        guard let iso, !iso.isEmpty else { return nil }
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]

        guard let date = withFraction.date(from: iso) ?? plain.date(from: iso) else {
            return nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }

    static func initials(_ name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

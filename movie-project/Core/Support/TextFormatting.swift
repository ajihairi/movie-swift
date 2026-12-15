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
}

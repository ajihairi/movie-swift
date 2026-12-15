//
//  Typography.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI
import UIKit

extension Font {
    enum app {
        static func custom(
            _ name: String,
            size: CGFloat,
            relativeTo style: Font.TextStyle,
            fallbackWeight: Font.Weight = .regular
        ) -> Font {
            if UIFont(name: name, size: size) != nil {
                return .custom(name, size: size, relativeTo: style)
            }
            return .system(size: size, weight: fallbackWeight)
        }

        static var display: Font {
            custom(
                "Inter-SemiBold",
                size: 32,
                relativeTo: .largeTitle,
                fallbackWeight: .semibold
            )
        }

        static var title: Font {
            custom(
                "Inter-SemiBold",
                size: 24,
                relativeTo: .title2,
                fallbackWeight: .semibold
            )
        }

        static var section: Font {
            custom(
                "Inter-SemiBold",
                size: 18,
                relativeTo: .headline,
                fallbackWeight: .semibold
            )
        }

        static var cardTitle: Font {
            custom(
                "Inter-SemiBold",
                size: 15,
                relativeTo: .subheadline,
                fallbackWeight: .semibold
            )
        }

        static var body: Font {
            custom(
                "Inter-Regular",
                size: 15,
                relativeTo: .body
            )
        }

        static var bodyMedium: Font {
            custom(
                "Inter-Medium",
                size: 15,
                relativeTo: .body,
                fallbackWeight: .medium
            )
        }

        static var meta: Font {
            custom(
                "Inter-Regular",
                size: 12,
                relativeTo: .caption
            )
        }

        static var label: Font {
            custom(
                "Inter-Medium",
                size: 11,
                relativeTo: .caption2,
                fallbackWeight: .medium
            )
        }

        static var eyebrow: Font {
            custom(
                "Inter-Medium",
                size: 10,
                relativeTo: .caption2,
                fallbackWeight: .medium
            )
        }

        static var badge: Font {
            custom(
                "Inter-Medium",
                size: 10,
                relativeTo: .caption2,
                fallbackWeight: .medium
            )
        }
    }
}

enum AppMetrics {
    // sizing chart pattern
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24

    // radius value
    static let radiusSmall: CGFloat = 8
    static let radiusCard: CGFloat = 12
    static let radiusLarge: CGFloat = 16

    // border and spacing
    static let border: CGFloat = 1
    static let gridSpacing: CGFloat = 12
}

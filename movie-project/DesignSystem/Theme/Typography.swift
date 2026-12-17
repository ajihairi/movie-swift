//
//  Typography.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

extension UIFont {
    enum app {
        static func custom(
            _ name: String,
            size: CGFloat,
            textStyle: UIFont.TextStyle,
            fallbackWeight: UIFont.Weight = .regular
        ) -> UIFont {
            let baseFont = UIFont(name: name, size: size)
                ?? UIFont.systemFont(ofSize: size, weight: fallbackWeight)
            return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: baseFont)
        }

        static var display: UIFont {
            custom(
                "Inter-SemiBold",
                size: 32,
                textStyle: .largeTitle,
                fallbackWeight: .semibold
            )
        }

        static var title: UIFont {
            custom(
                "Inter-SemiBold",
                size: 24,
                textStyle: .title2,
                fallbackWeight: .semibold
            )
        }

        static var section: UIFont {
            custom(
                "Inter-SemiBold",
                size: 18,
                textStyle: .headline,
                fallbackWeight: .semibold
            )
        }

        static var cardTitle: UIFont {
            custom(
                "Inter-SemiBold",
                size: 15,
                textStyle: .subheadline,
                fallbackWeight: .semibold
            )
        }

        static var body: UIFont {
            custom(
                "Inter-Regular",
                size: 15,
                textStyle: .body
            )
        }

        static var bodyMedium: UIFont {
            custom(
                "Inter-Medium",
                size: 15,
                textStyle: .body,
                fallbackWeight: .medium
            )
        }

        static var meta: UIFont {
            custom(
                "Inter-Regular",
                size: 12,
                textStyle: .caption1
            )
        }

        static var metaSemibold: UIFont {
            custom(
                "Inter-SemiBold",
                size: 12,
                textStyle: .caption1,
                fallbackWeight: .semibold
            )
        }

        static var label: UIFont {
            custom(
                "Inter-Medium",
                size: 11,
                textStyle: .caption2,
                fallbackWeight: .medium
            )
        }

        static var button: UIFont {
            custom(
                "Inter-SemiBold",
                size: 15,
                textStyle: .body,
                fallbackWeight: .semibold
            )
        }

        static var badge: UIFont {
            custom(
                "Inter-Medium",
                size: 10,
                textStyle: .caption2,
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

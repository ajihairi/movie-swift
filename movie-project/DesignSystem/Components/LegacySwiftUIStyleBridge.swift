//
//  LegacySwiftUIStyleBridge.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI
import UIKit

// TEMPORARY: bridge style SwiftUI selama migrasi UIKit; dihapus setelah View SwiftUI pindah (M10).

extension Color {
    enum app {
        static let background = Color(uiColor: UIColor.app.background)
        static let surface = Color(uiColor: UIColor.app.surface)
        static let primary = Color(uiColor: UIColor.app.primary)
        static let secondary = Color(uiColor: UIColor.app.secondary)
        static let textPrimary = Color(uiColor: UIColor.app.textPrimary)
        static let textSecondary = Color(uiColor: UIColor.app.textSecondary)
        static let inactiveSurface = Color(uiColor: UIColor.app.inactiveSurface)
        static let border = Color(uiColor: UIColor.app.border)
        static let disabledBackground = Color(uiColor: UIColor.app.disabledBackground)
        static let alert = Color(uiColor: UIColor.app.alert)
        static let reviewBackground = Color(uiColor: UIColor.app.reviewBackground)
    }
}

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
            custom("Inter-SemiBold", size: 32, relativeTo: .largeTitle, fallbackWeight: .semibold)
        }

        static var title: Font {
            custom("Inter-SemiBold", size: 24, relativeTo: .title2, fallbackWeight: .semibold)
        }

        static var section: Font {
            custom("Inter-SemiBold", size: 18, relativeTo: .headline, fallbackWeight: .semibold)
        }

        static var cardTitle: Font {
            custom("Inter-SemiBold", size: 15, relativeTo: .subheadline, fallbackWeight: .semibold)
        }

        static var body: Font {
            custom("Inter-Regular", size: 15, relativeTo: .body)
        }

        static var bodyMedium: Font {
            custom("Inter-Medium", size: 15, relativeTo: .body, fallbackWeight: .medium)
        }

        static var meta: Font {
            custom("Inter-Regular", size: 12, relativeTo: .caption)
        }

        static var label: Font {
            custom("Inter-Medium", size: 11, relativeTo: .caption2, fallbackWeight: .medium)
        }

        static var button: Font {
            custom("Inter-SemiBold", size: 15, relativeTo: .body, fallbackWeight: .semibold)
        }

        static var badge: Font {
            custom("Inter-Medium", size: 10, relativeTo: .caption2, fallbackWeight: .medium)
        }
    }
}

extension View {
    func appBackground() -> some View {
        background(Color.app.background.ignoresSafeArea())
    }

    func appSurface(
        _ fill: Color = .app.surface,
        radius: CGFloat = AppMetrics.radiusCard,
        border: Color? = .app.border
    ) -> some View {
        background(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(fill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(border ?? .clear, lineWidth: AppMetrics.border)
        )
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    func appPill(
        _ fill: Color = .app.inactiveSurface,
        border: Color? = .app.border
    ) -> some View {
        background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(border ?? .clear, lineWidth: AppMetrics.border))
            .clipShape(Capsule())
    }
}

struct AppButtonStyle: ButtonStyle {
    var accent: Color = .app.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app.label)
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(accent)
            .padding(.horizontal, AppMetrics.lg)
            .padding(.vertical, AppMetrics.sm + 2)
            .frame(maxWidth: .infinity)
            .background(
                Capsule().fill(
                    configuration.isPressed ? accent.opacity(15) : Color.clear
                )
            )
            .overlay(
                Capsule().strokeBorder(accent, lineWidth: AppMetrics.border)
            )
            .contentShape(Capsule())
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

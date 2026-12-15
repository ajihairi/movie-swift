//
//  SurfaceStyle.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

extension View {
    func appBackground() -> some View {
        background(Color.app.background.ignoresSafeArea())
    }

    /// Styling surface: solid fill, hairline border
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
                .strokeBorder(
                    border ?? .clear,
                    lineWidth: AppMetrics.border
                )
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: radius,
                style: .continuous
            )
        )
    }

    func appPill(_ fill: Color = .app.inactiveSurface, border: Color? = .app.border) -> some View {
        background(Capsule().fill(fill))
            .overlay(
                Capsule().strokeBorder(
                    border ?? .clear,
                    lineWidth: AppMetrics.border
                )
            )
            .clipShape(Capsule())
    }
}

// setujp primary button / reusable surface style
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
                Capsule().strokeBorder(
                    accent,
                    lineWidth: AppMetrics.border
                )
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

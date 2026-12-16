//
//  ScreenHeaders.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct ScreenHeader: View {
    let title: String?
    var badge: String?
    var subtitle: String?
    var searchField: SearchField?
    var chipSection: ChipSection?

    init(
        title: String? = nil,
        badge: String? = nil,
        subtitle: String? = nil,
        searchField: SearchField? = nil,
        chipSection: ChipSection? = nil
    ) {
        self.title = title
        self.badge = badge
        self.subtitle = subtitle
        self.searchField = searchField
        self.chipSection = chipSection
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.lg) {
            VStack(alignment: .leading, spacing: AppMetrics.sm) {
                HStack(alignment: .firstTextBaseline, spacing: AppMetrics.sm) {
                    if let title {
                        Text(title)
                            .font(.app.display)
                            .foregroundStyle(Color.app.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if let badge {
                        Text(badge)
                            .font(.app.label)
                            .foregroundStyle(Color.app.textPrimary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .appPill(
                                Color.app.inactiveSurface,
                                border: Color.app.border
                            )
                    }
                }

                if let subtitle {
                    Text(subtitle)
                        .font(.app.body)
                        .foregroundStyle(Color.app.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if let searchField {
                searchField
            }

            if let chipSection {
                chipSection
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.app.textPrimary)
                .frame(width: 36, height: 36)
                .appSurface(Color.app.surface, radius: 18)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Back")
    }
}

//
//  ScreenHeaders.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct ScreenHeader: View {
    let title: String
    var badge: String?
    var subtitle: String?
    var searchField: SearchField?
    var chipSection: ChipSection?

    init(
        title: String,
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
                    Text(title)
                        .font(.app.display)
                        .foregroundStyle(Color.app.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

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

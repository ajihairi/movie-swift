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
    var isTranslucent = false

    init(
        title: String? = nil,
        badge: String? = nil,
        subtitle: String? = nil,
        searchField: SearchField? = nil,
        chipSection: ChipSection? = nil,
        isTranslucent: Bool = false
    ) {
        self.title = title
        self.badge = badge
        self.subtitle = subtitle
        self.searchField = searchField
        self.chipSection = chipSection
        self.isTranslucent = isTranslucent
    }

    private var displayTitle: String? {
        guard let title, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return title
    }

    private var displaySubtitle: String? {
        guard let subtitle, !subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.lg) {
            if displayTitle != nil || displaySubtitle != nil {
                VStack(alignment: .leading, spacing: AppMetrics.sm) {
                    if let title = displayTitle {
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
                    }

                    if let subtitle = displaySubtitle {
                        Text(subtitle)
                            .font(.app.body)
                            .foregroundStyle(Color.app.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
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
        .background(Color.app.background.opacity(isTranslucent ? 0.10 : 0))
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

struct SectionHeader: View {
    let title: String
    var trailing: String?
    var accent: Color = .app.primary

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppMetrics.sm) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(accent)
                    .frame(width: 3, height: 14)
                Text(title)
                    .font(.app.section)
                    .foregroundStyle(Color.app.textPrimary)
            }

            Spacer(minLength: AppMetrics.sm)

            if let trailing {
                Text(trailing)
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(Color.app.textSecondary)
            }
        }
    }
}

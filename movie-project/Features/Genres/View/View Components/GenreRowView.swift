//
//  GenreRowView.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct GenreRowView: View {
    let cell: GenreCell
    let accent: Color

    var body: some View {
        HStack(spacing: AppMetrics.md) {
            RoundedRectangle(cornerRadius: AppMetrics.radiusSmall, style: .continuous)
                .fill(Color.app.inactiveSurface)
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: cell.symbol)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(accent)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(cell.name)
                    .font(.app.section)
                    .foregroundStyle(Color.app.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                /*Text(cell.technicalLabel)
                    .font(.app.meta)
                    .foregroundStyle(Color.app.textSecondary)*/
            }

            Spacer(minLength: 0)
        }
        .padding(AppMetrics.md + 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appSurface(Color.app.surface)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(cell.name) genre")
    }
}

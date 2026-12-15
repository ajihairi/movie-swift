//
//  GenreTileView.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct GenreTile: View {
    let cell: GenreCell
    let accent: Color
    var onAppear: (() -> Void)?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: AppMetrics.md) {
                HStack(alignment: .top, spacing: AppMetrics.sm) {
                    RoundedRectangle(cornerRadius: AppMetrics.radiusSmall, style: .continuous)
                        .fill(Color.app.primary.opacity(0.10))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: cell.symbol)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(accent)
                        )

                    Spacer(minLength: 0)

                    /*Text(cell.technicalLabel)
                        .font(.app.badge)
                        .foregroundStyle(Color.app.textSecondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .appPill(Color.app.inactiveSurface, border: Color.app.border)*/
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(cell.name)
                        .font(.app.section)
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(AppMetrics.md + 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    Color.app.textPrimary

                    if let url = cell.featuredImageURL {
                        GeometryReader { proxy in
                            CachedAsyncImage(url: url)
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .clipped()
                        }
                    }

                    Color.black.opacity(0.10)
                }
            }
            .clipShape(
                RoundedRectangle(cornerRadius: AppMetrics.radiusCard, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppMetrics.radiusCard, style: .continuous)
                    .strokeBorder(Color.app.border, lineWidth: AppMetrics.border)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .onAppear { onAppear?() }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(cell.name) genre")
    }
}

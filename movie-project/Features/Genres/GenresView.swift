//
//  GenresView.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct GenresView: View {
    @StateObject private var presenter: GenresPresenter

    private let columns = [
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing),
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing)
    ]

    init(presenter: GenresPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppMetrics.xxl) {
                ScreenHeader(
                    eyebrow: "TMDB Protocol",
                    title: "Explore Genres",
                    badge: presenter.categoryLabel,
                    subtitle: "Every official movie genre, straight from TMDB. Pick one to start browsing."
                )

                if let banner = presenter.banner {
                    InfoBanner(message: banner, accent: .app.secondary) {
                        presenter.dismissBanner()
                    }
                }

                content
            }
            .padding(.horizontal, AppMetrics.xl)
            .padding(.top, AppMetrics.md)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .appBackground()
        .refreshable { await presenter.refresh() }
        .task { await presenter.onAppear() }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .loading:
            skeletonGrid
        case .error(let message):
            StateCard(
                kind: .error,
                title: "Genres unavailable",
                message: message
            ) {
                Task { await presenter.retry() }
            }
        case .empty:
            StateCard(
                kind: .empty,
                title: "No genres yet",
                message: "TMDB returned an empty genre list. That is unusual — try again in a moment."
            ) {
                Task { await presenter.retry() }
            }
        case .loaded(let cells):
            LazyVGrid(columns: columns, spacing: AppMetrics.gridSpacing) {
                ForEach(Array(cells.enumerated()), id: \.element.id) { index, cell in
                    GenreTile(cell: cell, accent: index.isMultiple(of: 2) ? .app.primary : .app.secondary)
                }
            }
        }
    }

    private var skeletonGrid: some View {
        LazyVGrid(columns: columns, spacing: AppMetrics.gridSpacing) {
            ForEach(0..<6, id: \.self) { _ in
                SkeletonBlock(height: 104)
            }
        }
    }
}

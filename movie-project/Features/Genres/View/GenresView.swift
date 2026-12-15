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
    @State private var showViewModeSheet = false
    @State private var showSortSheet = false
    @State private var draftViewMode: GenreViewMode = .grid
    @State private var draftSortOption: GenreSortOption = .ascending

    private let columns = [
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing),
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing)
    ]

    init(presenter: GenresPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        ZStack {
            RefreshableScreen(
                onRefresh: {
                    await presenter.refresh()
                },
                header: {
                    ScreenHeader(
                        title: "Explore Genres",
                        badge: presenter.categoryLabel,
                        subtitle: "Every official movie genre. Pick one to start browsing.",
                        chipSection: ChipSection(
                            chips: [
                                FilterChip(
                                    title: presenter.viewMode.title,
                                    systemImage: presenter.viewMode.symbol,
                                    isSelected: presenter.viewMode != .grid
                                ) {
                                    draftViewMode = presenter.viewMode
                                    showViewModeSheet = true
                                },
                                FilterChip(
                                    title: presenter.sortOption.title,
                                    systemImage: "arrow.up.arrow.down",
                                    isSelected: presenter.sortOption != .ascending
                                ) {
                                    draftSortOption = presenter.sortOption
                                    showSortSheet = true
                                }
                            ],
                            resetAction: resetAction
                        )
                    )
                    .padding(.horizontal, AppMetrics.xl)
                    .padding(.top, AppMetrics.md)
                    .padding(.bottom, AppMetrics.md)
                },
                content: {
                    if let banner = presenter.banner {
                        InfoBanner(message: banner, accent: .app.secondary) {
                            presenter.dismissBanner()
                        }
                    }

                    content
                }
            )
            .task { await presenter.onAppear() }
            .toolbar(.hidden, for: .navigationBar)

            if showViewModeSheet {
                BottomSheet(
                    title: "Select View Mode",
                    onApply: {
                        presenter.applyViewMode(draftViewMode)
                        showViewModeSheet = false
                    },
                    onDismiss: {
                        showViewModeSheet = false
                    }
                ) {
                    ForEach(GenreViewMode.allCases) { mode in
                        FilterOptionView(title: mode.title, isSelected: draftViewMode == mode) {
                            draftViewMode = mode
                        }
                    }
                }
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }

            if showSortSheet {
                BottomSheet(
                    title: "Select Sort",
                    onApply: {
                        presenter.applySort(draftSortOption)
                        showSortSheet = false
                    },
                    onDismiss: {
                        showSortSheet = false
                    }
                ) {
                    ForEach(GenreSortOption.allCases) { option in
                        FilterOptionView(title: option.title, isSelected: draftSortOption == option) {
                            draftSortOption = option
                        }
                    }
                }
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }
        }
    }

    private var resetAction: (() -> Void)? {
        guard presenter.viewMode != .grid || presenter.sortOption != .ascending else {
            return nil
        }
        return {
            presenter.resetFilters()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .loading:
            skeletonGrid
        case .error(let message):
            StateCard(
                kind: .error,
                title: "Genre gagal keload",
                message: message
            ) {
                Task { await presenter.retry() }
            }
        case .empty:
            StateCard(
                kind: .empty,
                title: "Data Kosong",
                message: "try again in a moment."
            ) {
                Task { await presenter.retry() }
            }
        case .loaded(let cells):
            loadedContent(cells)
        }
    }

    @ViewBuilder
    private func loadedContent(_ cells: [GenreCell]) -> some View {
        switch presenter.viewMode {
        case .grid:
            LazyVGrid(columns: columns, spacing: AppMetrics.gridSpacing) {
                ForEach(Array(cells.enumerated()), id: \.element.id) { index, cell in
                    GenreTile(
                        cell: cell,
                        accent: index.isMultiple(of: 2) ? .app.primary : .app.secondary,
                        onAppear: {
                            Task { await presenter.onAppear(of: cell) }
                        }
                    )
                }
            }
        case .list:
            LazyVStack(spacing: AppMetrics.sm) {
                ForEach(Array(cells.enumerated()), id: \.element.id) { index, cell in
                    GenreRowView(
                        cell: cell,
                        accent: index.isMultiple(of: 2) ? .app.primary : .app.secondary,
                        onAppear: {
                            Task { await presenter.onAppear(of: cell) }
                        }
                    )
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

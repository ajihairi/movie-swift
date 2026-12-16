//
//  MoviesView.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct MoviesView: View {
    @StateObject private var presenter: MoviesPresenter
    @State private var showGenreSheet = false
    @State private var showSortSheet = false
    @State private var draftGenre: Genre?
    @State private var draftSort: MovieSort = .popular

    private let columns = [
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing),
        GridItem(.flexible(), spacing: AppMetrics.gridSpacing)
    ]

    init(presenter: MoviesPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        RefreshableScreen(
            onRefresh: {
                await presenter.refresh()
            },
            header: {
                VStack(alignment: .leading, spacing: AppMetrics.md) {
                    HStack {
                        BackButton()
                        Spacer(minLength: 0)
                    }

                    ScreenHeader(
                        title: presenter.selectedGenre.name,
                        badge: nil,
                        subtitle: "Movies · Genre #\(presenter.selectedGenre.id)",
                        chipSection: ChipSection(
                            chips: [
                                FilterChip(
                                    title: presenter.selectedGenre.name,
                                    systemImage: "line.3.horizontal.decrease",
                                    isSelected: true
                                ) {
                                    draftGenre = presenter.selectedGenre
                                    showGenreSheet = true
                                },
                                FilterChip(
                                    title: presenter.sort.title,
                                    systemImage: "arrow.up.arrow.down",
                                    isSelected: presenter.sort != .popular
                                ) {
                                    draftSort = presenter.sort
                                    showSortSheet = true
                                }
                            ],
                            resetAction: nil
                        )
                    )

                    if let pageInfo = presenter.pageInfo {
                        Text(pageInfo)
                            .font(.app.label)
                            .tracking(1.2)
                            .foregroundStyle(Color.app.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .padding(.horizontal, AppMetrics.xl)
                .padding(.top, AppMetrics.md)
                .padding(.bottom, AppMetrics.md)
            },
            content: {
                VStack(alignment: .leading, spacing: AppMetrics.lg) {
                    if let banner = presenter.banner {
                        InfoBanner(message: banner, accent: .app.secondary) {
                            presenter.dismissBanner()
                        }
                    }

                    content
                    footer
                }
            }
        )
        .task { await presenter.onAppear() }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showGenreSheet) {
            BottomSheet(
                title: "Select Genre",
                onApply: {
                    let chosen = draftGenre
                    showGenreSheet = false
                    if let chosen {
                        Task { await presenter.selectGenre(chosen) }
                    }
                },
                onDismiss: {
                    showGenreSheet = false
                }
            ) {
                ForEach(presenter.allGenres) { genre in
                    FilterOptionView(
                        title: genre.name,
                        isSelected: draftGenre?.id == genre.id
                    ) {
                        draftGenre = genre
                    }
                }
            }
            .presentationBackground(.clear)
        }
        .fullScreenCover(isPresented: $showSortSheet) {
            BottomSheet(
                title: "Select Sort",
                onApply: {
                    let chosen = draftSort
                    showSortSheet = false
                    Task { await presenter.selectSort(chosen) }
                },
                onDismiss: {
                    showSortSheet = false
                }
            ) {
                ForEach(MovieSort.allCases) { sort in
                    FilterOptionView(
                        title: sort.title,
                        isSelected: draftSort == sort
                    ) {
                        draftSort = sort
                    }
                }
            }
            .presentationBackground(.clear)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .loading:
            LazyVGrid(columns: columns, spacing: AppMetrics.xl) {
                ForEach(0..<4, id: \.self) { _ in
                    SkeletonBlock(height: 240)
                }
            }
        case .error(let message):
            StateCard(
                kind: .error,
                title: "Couldn't load movies",
                message: message
            ) {
                Task { await presenter.retry() }
            }
        case .empty:
            StateCard(
                kind: .empty,
                title: "Nothing here yet",
                message: "TMDB has no movies for \(presenter.selectedGenre.name) with this sort. Try another sort or genre."
            ) {
                Task { await presenter.retry() }
            }
        case .loaded:
            LazyVGrid(columns: columns, spacing: AppMetrics.xl) {
                ForEach(presenter.movies) { movie in
                    Button {
                        presenter.open(movie)
                    } label: {
                        PosterCard(movie: movie)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .onAppear {
                        Task { await presenter.onAppear(of: movie) }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch presenter.footer {
        case .none:
            EmptyView()
        case .loading:
            FooterLoading()
        case .error(let message):
            InlineRetryFooter(message: message, accent: .app.secondary) {
                Task { await presenter.retryFooter() }
            }
        case .end:
            VStack(spacing: 6) {
                Rectangle()
                    .fill(Color.app.border)
                    .frame(height: 1)
                Text("End of results\(endSuffix)")
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.4)
                    .foregroundStyle(Color.app.textSecondary)
                    .padding(.top, AppMetrics.sm)
            }
        }
    }

    private var endSuffix: String {
        guard let pageInfo = presenter.pageInfo else { return "" }
        return " · \(pageInfo.lowercased())"
    }
}

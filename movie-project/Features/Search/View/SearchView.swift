//
//  SearchView.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct SearchView: View {
    @StateObject private var presenter: SearchPresenter

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 0),
        count: 3
    )

    init(presenter: SearchPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        RefreshableScreen(
            contentHorizontalPadding: 0,
            onRefresh: {
                await presenter.refresh()
            },
            header: {
                ScreenHeader(
                    title: "",
                    subtitle: "",
                    searchField: SearchField(
                        text: queryBinding,
                        placeholder: "Search movies",
                        onSubmit: {
                            Task { await presenter.submitSearch() }
                        }
                    )
                )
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
                        .padding(.horizontal, AppMetrics.xl)
                    }

                    content
                    footer
                        .padding(.horizontal, AppMetrics.xl)
                }
            }
        )
        .task { await presenter.onAppear() }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var queryBinding: Binding<String> {
        Binding(
            get: { presenter.query },
            set: { newValue in
                let wasEmpty = presenter.query.isEmpty
                presenter.updateQuery(newValue)
                if newValue.isEmpty, !wasEmpty {
                    Task { await presenter.submitSearch() }
                }
            }
        )
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .loading:
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(0..<8, id: \.self) { _ in
                    SkeletonBlock(height: 250)
                }
            }
        case .error(let message):
            StateCard(
                kind: .error,
                title: "Error Loading Movies",
                message: message
            ) {
                Task { await presenter.retry() }
            }
            .padding(.horizontal, AppMetrics.xl)
        case .empty:
            StateCard(
                kind: .empty,
                title: "Not found",
                message: "Try another keyword."
            ) {
                Task { await presenter.retry() }
            }
            .padding(.horizontal, AppMetrics.xl)
        case .loaded:
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(Array(presenter.movies.enumerated()), id: \.element.id) { index, movie in
                    Button {
                        presenter.open(movie)
                    } label: {
                        SearchPosterTile(movie: movie)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .onAppear {
                        if index >= presenter.movies.count - 4 {
                            Task { await presenter.onAppear(of: movie) }
                        }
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
            FooterLoading(label: "Loading...")
        case .error(let message):
            InlineRetryFooter(message: message, accent: .app.secondary) {
                Task { await presenter.retryFooter() }
            }
        case .end:
            VStack(spacing: 6) {
                Rectangle()
                    .fill(Color.app.border)
                    .frame(height: 1)
            }
        }
    }
}

//
//  ReviewsView.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct ReviewsView: View {
    @StateObject private var presenter: ReviewsPresenter

    init(presenter: ReviewsPresenter) {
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
                        title: "Reviews",
                        badge: presenter.totalResults > 0
                            ? TextFormatting.compactCount(presenter.totalResults)
                            : nil,
                        subtitle: presenter.movie.title
                    )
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

                    ReviewsSummaryCard(
                        movie: presenter.movie,
                        reviewCount: max(presenter.totalResults, 0)
                    )

                    content
                    footer
                }
            }
        )
        .task { await presenter.onAppear() }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .loading:
            VStack(spacing: AppMetrics.md) {
                SkeletonBlock(height: 150)
                SkeletonBlock(height: 150)
                SkeletonBlock(height: 150)
            }
        case .error(let message):
            StateCard(
                kind: .error,
                title: "Couldn't load reviews",
                message: message
            ) {
                Task { await presenter.retry() }
            }
        case .empty:
            StateCard(
                kind: .empty,
                title: "No reviews yet",
                message: "Nobody has reviewed \(presenter.movie.title) on TMDB. Check back later."
            ) {
                Task { await presenter.retry() }
            }
        case .loaded:
            VStack(spacing: 1) {
                ForEach(presenter.reviews) { review in
                    ReviewCard(review: review)
                        .onAppear {
                            Task { await presenter.onAppear(of: review) }
                        }
                    Divider()
                        .overlay(Color.app.border)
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
            FooterLoading(label: "Loading more reviews")
        case .error(let message):
            InlineRetryFooter(message: message, accent: .app.secondary) {
                Task { await presenter.retryFooter() }
            }
        case .end:
            VStack(spacing: 6) {
                Rectangle()
                    .fill(Color.app.border)
                    .frame(height: 1)
                Text(endLabel)
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.4)
                    .foregroundStyle(Color.app.textSecondary)
                    .padding(.top, AppMetrics.sm)
            }
        }
    }

    private var endLabel: String {
        guard let pageInfo = presenter.pageInfo else { return "End of reviews" }
        return "End of reviews · \(pageInfo.lowercased())"
    }
}

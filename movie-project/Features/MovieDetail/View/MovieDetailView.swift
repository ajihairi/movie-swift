//
//  MovieDetailView.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct MovieDetailView: View {
    @StateObject private var presenter: MovieDetailPresenter
    @State private var trailerToPlay: Trailer?

    init(presenter: MovieDetailPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        RefreshableScreen(
            isTranslucent: true,
            contentHorizontalPadding: 0,
            onRefresh: {
                await presenter.refresh()
            },
            header: {
                HStack {
                    BackButton()
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, AppMetrics.xl)
                .padding(.top, AppMetrics.md)
                .padding(.bottom, AppMetrics.sm)
            },
            content: {
                VStack(alignment: .leading, spacing: 0) {
                    backdrop

                    VStack(alignment: .leading, spacing: AppMetrics.xl) {
                        if let banner = presenter.banner {
                            InfoBanner(message: banner, accent: .app.secondary) {
                                presenter.dismissBanner()
                            }
                        }

                        titleBlock

                        if case .failed(let message) = presenter.detailState {
                            InlineRetryFooter(message: message, accent: .app.secondary) {
                                Task { await presenter.retryDetail() }
                            }
                        }

                        statsRow
                        synopsisSection
                        trailerSection
                        reviewsSection
                    }
                    .padding(.horizontal, AppMetrics.xl)
                    .padding(.top, AppMetrics.lg)
                }
            }
        )
        .task { await presenter.onAppear() }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $trailerToPlay) { trailer in
            TrailerSheet(trailer: trailer)
                .presentationBackground(Color.black)
        }
    }

    private var backdrop: some View {
        CachedAsyncImage(url: presenter.backdropURL)
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .clipped()
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: AppMetrics.sm) {
            Text(presenter.title)
                .font(.app.display)
                .foregroundStyle(Color.app.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            if let tagline = presenter.tagline {
                Text("“\(tagline)”")
                    .font(.app.bodyMedium)
                    .italic()
                    .foregroundStyle(Color.app.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(presenter.metaLine)
                .font(.app.meta)
                .foregroundStyle(Color.app.textSecondary)

            if !presenter.genres.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: AppMetrics.sm) {
                        ForEach(presenter.genres) { genre in
                            InfoChip(text: genre.name, accent: .app.textPrimary)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .padding(.top, 2)
            }
        }
    }

    private var statsRow: some View {
        HStack(alignment: .center, spacing: AppMetrics.md) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index < presenter.filledStars ? "star.fill" : "star")
                            .font(.system(size: 20))
                            .foregroundStyle(
                                index < presenter.filledStars
                                    ? Color.app.primary
                                    : Color.app.inactiveSurface
                            )
                            .frame(width: 20, height: 20)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rating \(TextFormatting.rating(presenter.score))")

                HStack(alignment: .center, spacing: 6) {
                    Text("Score")
                        .font(.app.label)
                        .textCase(.uppercase)
                        .tracking(1.2)
                        .foregroundStyle(Color.app.textSecondary)
                        .lineLimit(1)
                    Text(presenter.votesText)
                        .font(.app.meta)
                        .foregroundStyle(Color.app.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(AppMetrics.md)
            .frame(maxWidth: .infinity, minHeight: 72, maxHeight: 72, alignment: .leading)
            .appSurface(Color.app.surface)

            VStack(alignment: .leading, spacing: 4) {
                Text("Status")
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                Text(presenter.statusText)
                    .font(.app.cardTitle)
                    .foregroundStyle(Color.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .padding(AppMetrics.md)
            .frame(maxWidth: .infinity, minHeight: 72, maxHeight: 72, alignment: .leading)
            .appSurface(Color.app.primary, border: nil)
        }
        .frame(maxWidth: .infinity)
    }

    private var synopsisSection: some View {
        VStack(alignment: .leading, spacing: AppMetrics.md) {
            SectionHeader(title: "Synopsis")

            VStack(alignment: .leading, spacing: AppMetrics.sm) {
                Text(presenter.overview)
                    .font(.app.body)
                    .foregroundStyle(Color.app.disabledBackground)
                    .lineSpacing(5)
                    .lineLimit(presenter.isSynopsisExpanded ? nil : 5)
                    .fixedSize(horizontal: false, vertical: true)

                if presenter.canExpandSynopsis {
                    Button(presenter.isSynopsisExpanded ? "Show less" : "Read full synopsis") {
                        presenter.toggleSynopsis()
                    }
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(Color.app.disabledBackground)
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppMetrics.lg)
            .appSurface(Color.app.inactiveSurface, border: nil)
        }
    }

    private var trailerSection: some View {
        VStack(alignment: .leading, spacing: AppMetrics.md) {
            SectionHeader(title: "Trailer", trailing: "YouTube")

            switch presenter.trailerState {
            case .loading:
                SkeletonBlock(height: 92)
            case .available(let trailer):
                trailerButton(trailer)
            case .unavailable:
                trailerUnavailable
            case .failed(let message):
                InlineRetryFooter(message: message, accent: .app.secondary) {
                    Task { await presenter.retryTrailer() }
                }
            }
        }
    }

    private func trailerButton(_ trailer: Trailer) -> some View {
        Button {
            trailerToPlay = trailer
        } label: {
            ZStack {
                Color.app.disabledBackground

                if let url = trailer.thumbnailURL {
                    GeometryReader { proxy in
                        CachedAsyncImage(url: url, contentMode: .fill)
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .clipped()
                    }
                }

                Color.black.opacity(0.40)

                HStack(alignment: .center, spacing: AppMetrics.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Watch trailer")
                            .font(.app.label)
                            .textCase(.uppercase)
                            .tracking(1.2)
                            .foregroundStyle(Color.white)
                        Text(trailer.name)
                            .font(.app.cardTitle)
                            .foregroundStyle(Color.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: AppMetrics.sm)

                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .padding(AppMetrics.lg)
            }
            .frame(height: 160)
            .clipShape(
                RoundedRectangle(cornerRadius: AppMetrics.radiusCard, style: .continuous)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Play trailer: \(trailer.name)")
    }

    private var trailerUnavailable: some View {
        HStack(spacing: AppMetrics.sm) {
            Image(systemName: "video.slash")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.app.textSecondary)
            Text("No trailer available for this title.")
                .font(.app.meta)
                .foregroundStyle(Color.app.textSecondary)
            Spacer(minLength: 0)
        }
        .padding(AppMetrics.lg)
        .appSurface(Color.app.surface)
    }

    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: AppMetrics.md) {
            SectionHeader(
                title: "Reviews",
                trailing: presenter.reviewTotalText,
                accent: .app.primary
            )

            switch presenter.reviewsState {
            case .loading:
                VStack(spacing: AppMetrics.md) {
                    SkeletonBlock(height: 120)
                    SkeletonBlock(height: 120)
                }
            case .empty:
                Text("No reviews yet. TMDB has nothing from members for this title.")
                    .font(.app.meta)
                    .foregroundStyle(Color.app.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(AppMetrics.lg)
                    .appSurface(Color.app.surface)
            case .failed(let message):
                InlineRetryFooter(message: message, accent: .app.secondary) {
                    Task { await presenter.retryReviews() }
                }
            case .loaded(let preview):
                VStack(spacing: 1) {
                    ForEach(preview.reviews) { review in
                        ReviewCard(review: review)
                        Divider()
                            .overlay(Color.app.border)
                    }
                }

                Button("All reviews") {}
                    .buttonStyle(AppButtonStyle(accent: .app.disabledBackground))
                    .disabled(true)
                    .padding(.top, AppMetrics.xs)
            }
        }
    }
}

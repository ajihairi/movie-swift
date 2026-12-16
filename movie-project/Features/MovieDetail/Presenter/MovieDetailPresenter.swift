//
//  MovieDetailPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Combine
import SwiftUI

private enum LoadOutcome<Value> {
    case success(Value)
    case failure(String)
}

@MainActor
final class MovieDetailPresenter: ObservableObject {
    let movie: MovieSummary

    @Published private(set) var detailState: MovieDetailState = .loading
    @Published private(set) var trailerState: TrailerState = .loading
    @Published private(set) var reviewsState: ReviewsPreviewState = .loading
    @Published private(set) var banner: String?
    @Published private(set) var isSynopsisExpanded = false

    private let interactor: MovieDetailInteractor
    private let router: MovieDetailRouting
    private var didLoad = false

    init(
        movie: MovieSummary,
        interactor: MovieDetailInteractor,
        router: MovieDetailRouting
    ) {
        self.movie = movie
        self.interactor = interactor
        self.router = router
    }

    private var detail: MovieDetail? {
        if case .loaded(let detail) = detailState { return detail }
        return nil
    }

    var title: String { detail?.title ?? movie.title }

    var tagline: String? {
        guard let tagline = detail?.tagline?.trimmingCharacters(in: .whitespacesAndNewlines),
              !tagline.isEmpty else { return nil }
        return tagline
    }

    var backdropURL: URL? {
        detail?.backdropURL ?? detail?.posterURL ?? movie.backdropURL ?? movie.posterURL
    }

    var yearText: String {
        TextFormatting.year(detail?.releaseDate ?? movie.releaseDate)
    }

    var runtimeText: String? {
        TextFormatting.runtime(detail?.runtime)
    }

    var metaLine: String {
        [yearText, runtimeText].compactMap { $0 }.joined(separator: "  •  ")
    }

    var genres: [Genre] { detail?.genres ?? [] }

    var overview: String {
        let raw = detail?.overview ?? movie.overview
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "No synopsis available for this title." : trimmed
    }

    var canExpandSynopsis: Bool { overview.count > 220 }

    var score: Double { detail?.voteAverage ?? movie.voteAverage }

    var filledStars: Int {
        min(max(Int(score / 2), 0), 5)
    }

    var votesText: String {
        TextFormatting.voteCount(detail?.voteCount ?? movie.voteCount)
    }

    var statusText: String {
        guard let status = detail?.status?.trimmingCharacters(in: .whitespacesAndNewlines),
              !status.isEmpty else { return "—" }
        return status
    }

    var reviewTotalText: String {
        if case .loaded(let preview) = reviewsState {
            return TextFormatting.compactCount(preview.total)
        }
        return "—"
    }

    func onAppear() async {
        guard !didLoad else { return }
        didLoad = true
        async let detailTask: Void = loadDetail()
        async let trailerTask: Void = loadTrailer()
        async let reviewsTask: Void = loadReviews()
        _ = await (detailTask, trailerTask, reviewsTask)
    }

    func retryDetail() async {
        await loadDetail()
    }

    func retryTrailer() async {
        await loadTrailer()
    }

    func retryReviews() async {
        await loadReviews()
    }

    func refresh() async {
        async let detailOutcome = fetchDetail()
        async let trailerOutcome = fetchTrailer()
        async let reviewsOutcome = fetchReviews()
        let (detailResult, trailerResult, reviewsResult) = await (
            detailOutcome,
            trailerOutcome,
            reviewsOutcome
        )

        var failures: [String] = []

        switch detailResult {
        case .success(let detail):
            detailState = .loaded(detail)
        case .failure(let message):
            if case .loaded = detailState {
                failures.append(message)
            } else {
                detailState = .failed(message)
            }
        }

        switch trailerResult {
        case .success(let trailer):
            trailerState = trailer.map { TrailerState.available($0) } ?? .unavailable
        case .failure(let message):
            switch trailerState {
            case .available, .unavailable:
                failures.append(message)
            default:
                trailerState = .failed(message)
            }
        }

        switch reviewsResult {
        case .success(let preview):
            reviewsState = preview.reviews.isEmpty ? .empty : .loaded(preview)
        case .failure(let message):
            switch reviewsState {
            case .loaded, .empty:
                failures.append(message)
            default:
                reviewsState = .failed(message)
            }
        }

        banner = failures.first
    }

    func toggleSynopsis() {
        isSynopsisExpanded.toggle()
    }

    func dismissBanner() {
        banner = nil
    }

    func openReviews() {
        router.showReviews(movie)
    }

    private func fetchDetail() async -> LoadOutcome<MovieDetail> {
        do {
            return .success(try await interactor.loadDetail(id: movie.id))
        } catch {
            return .failure(message(for: error))
        }
    }

    private func fetchTrailer() async -> LoadOutcome<Trailer?> {
        do {
            return .success(try await interactor.loadTrailer(id: movie.id))
        } catch {
            return .failure(message(for: error))
        }
    }

    private func fetchReviews() async -> LoadOutcome<ReviewsPreview> {
        do {
            return .success(try await interactor.loadReviewsPreview(id: movie.id))
        } catch {
            return .failure(message(for: error))
        }
    }

    private func loadDetail() async {
        detailState = .loading
        do {
            detailState = .loaded(try await interactor.loadDetail(id: movie.id))
        } catch {
            detailState = .failed(message(for: error))
        }
    }

    private func loadTrailer() async {
        trailerState = .loading
        do {
            if let trailer = try await interactor.loadTrailer(id: movie.id) {
                trailerState = .available(trailer)
            } else {
                trailerState = .unavailable
            }
        } catch {
            trailerState = .failed(message(for: error))
        }
    }

    private func loadReviews() async {
        reviewsState = .loading
        do {
            let preview = try await interactor.loadReviewsPreview(id: movie.id)
            reviewsState = preview.reviews.isEmpty ? .empty : .loaded(preview)
        } catch {
            reviewsState = .failed(message(for: error))
        }
    }

    private func message(for error: Error) -> String {
        (error as? APIError)?.userMessage ?? "Something went wrong."
    }
}

// MARK: - Builder

enum MovieDetailBuilder {
    @MainActor
    static func build(container: AppContainer, movie: MovieSummary) -> some View {
        let interactor = MovieDetailInteractor(service: container.service)
        let presenter = MovieDetailPresenter(
            movie: movie,
            interactor: interactor,
            router: container.router
        )
        return MovieDetailView(presenter: presenter)
    }
}

//
//  ReviewsPresenter.swift
//  movie-project
//
//  Created by Hamzhya on 16/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class ReviewsPresenter {
    let movie: MovieSummary

    private(set) var state: ReviewsViewState = .loading
    private(set) var reviews: [Review] = []
    private(set) var footer: ReviewsFooter = .none
    private(set) var pageInfo: String?
    private(set) var totalResults = 0
    private(set) var banner: String?

    var onChange: (() -> Void)?

    private let interactor: ReviewsInteractor
    private var didLoad = false
    private var loadToken = 0
    private var isLoadingMore = false

    init(movie: MovieSummary, interactor: ReviewsInteractor) {
        self.movie = movie
        self.interactor = interactor
    }

    func onAppear() async {
        guard !didLoad else { return }
        didLoad = true
        await loadFirstPage(showLoading: true)
    }

    func retry() async {
        await loadFirstPage(showLoading: true)
    }

    func refresh() async {
        guard state != .loading else { return }
        await loadFirstPage(showLoading: false)
    }

    func onAppear(of review: Review) async {
        guard let index = reviews.firstIndex(where: { $0.id == review.id }) else { return }
        guard index >= reviews.count - 2 else { return }
        await loadMore()
    }

    func retryFooter() async {
        footer = .none
        onChange?()
        await loadMore()
    }

    func dismissBanner() {
        banner = nil
        onChange?()
    }

    private func loadFirstPage(showLoading: Bool) async {
        loadToken += 1
        let token = loadToken

        if showLoading {
            state = .loading
            reviews = []
            footer = .none
            pageInfo = nil
            totalResults = 0
            banner = nil
            onChange?()
        }

        do {
            let batch = try await interactor.loadFirstPage()
            guard token == loadToken else { return }
            applyFirstPage(batch)
            banner = nil
            onChange?()
        } catch is CancellationError {
            return
        } catch {
            guard token == loadToken else { return }
            let message = message(for: error)
            if reviews.isEmpty {
                state = .error(message)
            } else {
                banner = message
            }
            onChange?()
        }
    }

    private func applyFirstPage(_ batch: ReviewBatch) {
        reviews = batch.reviews
        totalResults = batch.totalResults
        state = reviews.isEmpty ? .empty : .loaded
        footer = reviews.isEmpty ? .none : (batch.hasMore ? .none : .end)
        pageInfo = TextFormatting.page(batch.page, of: batch.totalPages)
    }

    private func loadMore() async {
        guard !isLoadingMore, interactor.hasMore, state == .loaded else { return }
        isLoadingMore = true
        footer = .loading
        onChange?()
        let token = loadToken
        defer { isLoadingMore = false }

        do {
            let batch = try await interactor.loadNextPage()
            guard token == loadToken else { return }
            reviews.append(contentsOf: batch.reviews)
            totalResults = max(totalResults, batch.totalResults)
            pageInfo = TextFormatting.page(batch.page, of: batch.totalPages)
            footer = (batch.reviews.isEmpty || !batch.hasMore) ? .end : .none
            onChange?()
        } catch is CancellationError {
            guard token == loadToken else { return }
            footer = .none
            onChange?()
        } catch {
            guard token == loadToken else { return }
            footer = .error(message(for: error))
            onChange?()
        }
    }

    private func message(for error: Error) -> String {
        (error as? APIError)?.userMessage ?? "Something went wrong loading reviews."
    }
}

// MARK: - Builder

enum ReviewsBuilder {
    @MainActor
    static func build(container: AppContainer, movie: MovieSummary) -> ReviewsVC {
        let interactor = ReviewsInteractor(service: container.service, movieID: movie.id)
        let presenter = ReviewsPresenter(movie: movie, interactor: interactor)
        return ReviewsVC(
            presenter: presenter,
            onBack: { [weak container] in container?.router.pop() }
        )
    }
}

//
//  ReviewsVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class ReviewsVC: UIViewController {
    @IBOutlet private weak var headerContainerView: UIView!
    @IBOutlet private weak var headerStackView: UIStackView!
    @IBOutlet private weak var backButton: BackButtonView!
    @IBOutlet private weak var titleRowStackView: UIStackView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var badgeContainerView: UIView!
    @IBOutlet private weak var badgeLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var contentStackView: UIStackView!
    @IBOutlet private weak var bannerContainerView: UIView!
    @IBOutlet private weak var summaryContainerView: UIView!
    @IBOutlet private weak var stateStackView: UIStackView!
    @IBOutlet private weak var reviewsTableView: IntrinsicTableView!
    @IBOutlet private weak var footerContainerView: UIView!

    private let presenter: ReviewsPresenter
    private let onBack: () -> Void
    private let refreshControl = UIRefreshControl()
    private var summaryCard: ReviewsSummaryCardView?
    private var bannerView: InfoBannerView?
    private var currentBannerMessage: String?

    init(presenter: ReviewsPresenter, onBack: @escaping () -> Void) {
        self.presenter = presenter
        self.onBack = onBack
        super.init(nibName: "ReviewsVC", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        styleView()
        setupHeader()
        setupScrollView()
        setupSummary()
        setupTableView()
        presenter.onChange = { [weak self] in self?.render() }
        render()
        Task { await presenter.onAppear() }
    }

    private func styleView() {
        view.backgroundColor = .app.background
        headerContainerView.backgroundColor = .app.background
        scrollView.backgroundColor = .app.background

        titleLabel.font = .app.display
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        subtitleLabel.font = .app.body
        subtitleLabel.textColor = .app.textSecondary
        subtitleLabel.numberOfLines = 0

        badgeContainerView.backgroundColor = .app.inactiveSurface
        badgeContainerView.layer.borderWidth = AppMetrics.border
        badgeContainerView.layer.borderColor = UIColor.app.border.cgColor
        badgeContainerView.layer.cornerRadius = 10
        badgeContainerView.layer.masksToBounds = true

        badgeLabel.font = .app.label
        badgeLabel.textColor = .app.textPrimary
        badgeLabel.numberOfLines = 1

        bannerContainerView.isHidden = true
        summaryContainerView.backgroundColor = .clear
        reviewsTableView.isHidden = true
        footerContainerView.isHidden = true
    }

    private func setupHeader() {
        backButton.onTap = { [weak self] in self?.onBack() }
        headerStackView.setCustomSpacing(AppMetrics.sm, after: titleRowStackView)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        spacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        titleRowStackView.addArrangedSubview(spacer)
    }

    private func setupScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        refreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        scrollView.refreshControl = refreshControl
    }

    private func setupSummary() {
        let card = ReviewsSummaryCardView(
            movie: presenter.movie,
            reviewCount: max(presenter.totalResults, 0)
        )
        card.translatesAutoresizingMaskIntoConstraints = false
        summaryContainerView.addSubview(card)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: summaryContainerView.topAnchor),
            card.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: summaryContainerView.bottomAnchor)
        ])
        summaryCard = card
    }

    private func setupTableView() {
        reviewsTableView.dataSource = self
        reviewsTableView.delegate = self
        reviewsTableView.prefetchDataSource = self
        reviewsTableView.backgroundColor = .app.background
        reviewsTableView.separatorStyle = .singleLine
        reviewsTableView.separatorColor = .app.border
        reviewsTableView.separatorInset = .zero
        reviewsTableView.rowHeight = UITableView.automaticDimension
        reviewsTableView.estimatedRowHeight = 160
        reviewsTableView.allowsSelection = false
        reviewsTableView.isScrollEnabled = false
        reviewsTableView.tableFooterView = UIView()
        reviewsTableView.register(
            UINib(nibName: "ReviewCardTableViewCell", bundle: nil),
            forCellReuseIdentifier: ReviewCardTableViewCell.reuseIdentifier
        )
    }

    private func render() {
        updateHeader()
        updateBanner()
        summaryCard?.configure(
            movie: presenter.movie,
            reviewCount: max(presenter.totalResults, 0)
        )
        renderState()
        renderFooter()
    }

    private func updateHeader() {
        subtitleLabel.text = presenter.movie.title
        if presenter.totalResults > 0 {
            badgeLabel.text = TextFormatting.compactCount(presenter.totalResults)
            badgeContainerView.isHidden = false
        } else {
            badgeLabel.text = nil
            badgeContainerView.isHidden = true
        }
    }

    private func updateBanner() {
        guard let message = presenter.banner else {
            bannerView?.removeFromSuperview()
            bannerView = nil
            currentBannerMessage = nil
            bannerContainerView.subviews.forEach { $0.removeFromSuperview() }
            bannerContainerView.isHidden = true
            return
        }

        bannerContainerView.isHidden = false
        if let bannerView {
            if currentBannerMessage != message {
                bannerView.configure(message: message, accent: .app.secondary)
                currentBannerMessage = message
            }
            return
        }

        let banner = InfoBannerView(message: message, accent: .app.secondary) { [weak self] in
            self?.presenter.dismissBanner()
        }
        banner.translatesAutoresizingMaskIntoConstraints = false
        bannerContainerView.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: bannerContainerView.topAnchor),
            banner.leadingAnchor.constraint(equalTo: bannerContainerView.leadingAnchor),
            banner.trailingAnchor.constraint(equalTo: bannerContainerView.trailingAnchor),
            banner.bottomAnchor.constraint(equalTo: bannerContainerView.bottomAnchor)
        ])
        bannerView = banner
        currentBannerMessage = message
    }

    private func renderState() {
        switch presenter.state {
        case .loading:
            reviewsTableView.isHidden = true
            stateStackView.isHidden = false
            showLoadingSkeletons()

        case .error(let message):
            reviewsTableView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .error,
                title: "Couldn't load reviews",
                message: message
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .empty:
            reviewsTableView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .empty,
                title: "No reviews yet",
                message: "Nobody has reviewed \(presenter.movie.title) on TMDB. Check back later."
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .loaded:
            stateStackView.isHidden = true
            clearStateStack()
            reviewsTableView.isHidden = false
            reviewsTableView.reloadData()
            reviewsTableView.invalidateIntrinsicContentSize()
        }
    }

    private func clearStateStack() {
        stateStackView.arrangedSubviews.forEach {
            stateStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
    }

    private func showLoadingSkeletons() {
        clearStateStack()
        for _ in 0..<3 {
            stateStackView.addArrangedSubview(SkeletonBlockView(height: 150))
        }
    }

    private func showStateCard(
        kind: StateCardView.Kind,
        title: String,
        message: String,
        onRetry: @escaping () -> Void
    ) {
        clearStateStack()
        let card = StateCardView(
            kind: kind,
            title: title,
            message: message,
            onRetry: onRetry
        )
        stateStackView.addArrangedSubview(card)
    }

    private func renderFooter() {
        footerContainerView.subviews.forEach { $0.removeFromSuperview() }

        switch presenter.footer {
        case .none:
            footerContainerView.isHidden = true
        case .loading:
            footerContainerView.isHidden = false
            embedFooter(FooterLoadingView(label: "Loading more reviews"))
        case .error(let message):
            footerContainerView.isHidden = false
            let footer = InlineRetryFooterView(
                message: message,
                accent: .app.secondary
            ) { [weak self] in
                Task { await self?.presenter.retryFooter() }
            }
            embedFooter(footer)
        case .end:
            footerContainerView.isHidden = false
            embedFooter(makeEndView())
        }
    }

    private func embedFooter(_ child: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        footerContainerView.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: footerContainerView.topAnchor),
            child.leadingAnchor.constraint(equalTo: footerContainerView.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: footerContainerView.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: footerContainerView.bottomAnchor)
        ])
    }

    private func makeEndView() -> UIView {
        let container = UIView()
        let line = UIView()
        let label = UILabel()
        let stack = UIStackView(arrangedSubviews: [line, label])

        line.translatesAutoresizingMaskIntoConstraints = false
        line.backgroundColor = .app.border

        let suffix = presenter.pageInfo.map { " · \($0.lowercased())" } ?? ""
        label.attributedText = NSAttributedString(
            string: "END OF REVIEWS\(suffix)",
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.app.textSecondary,
                .kern: 1.4
            ]
        )
        label.textAlignment = .center
        label.numberOfLines = 0

        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 6
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            line.heightAnchor.constraint(equalToConstant: 1),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        return container
    }

    private func loadMoreIfNeeded(at indexPath: IndexPath) {
        guard presenter.reviews.indices.contains(indexPath.row) else { return }
        let review = presenter.reviews[indexPath.row]
        Task { [weak self] in
            await self?.presenter.onAppear(of: review)
        }
    }

    @objc private func didPullRefresh(_ sender: UIRefreshControl) {
        Task { [weak self] in
            await self?.presenter.refresh()
            sender.endRefreshing()
        }
    }
}

extension ReviewsVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        presenter.reviews.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ReviewCardTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? ReviewCardTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(review: presenter.reviews[indexPath.row])
        cell.onHeightChange = { [weak self] in
            guard let self else { return }
            self.reviewsTableView.beginUpdates()
            self.reviewsTableView.endUpdates()
            self.reviewsTableView.invalidateIntrinsicContentSize()
        }
        return cell
    }
}

extension ReviewsVC: UITableViewDelegate {
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        loadMoreIfNeeded(at: indexPath)
    }
}

extension ReviewsVC: UITableViewDataSourcePrefetching {
    func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) {
        for indexPath in indexPaths {
            loadMoreIfNeeded(at: indexPath)
        }
    }
}

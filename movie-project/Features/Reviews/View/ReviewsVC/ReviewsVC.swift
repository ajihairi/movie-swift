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
    @IBOutlet private weak var tableView: UITableView!

    private let presenter: ReviewsPresenter
    private let onBack: () -> Void
    private let refreshControl = UIRefreshControl()
    private var summaryCard: ReviewsSummaryCardView?
    private var headerWidth: CGFloat = 0
    private var headerBannerMessage: String?
    private var lastFooterWidth: CGFloat = 0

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
        setupTableView()
        presenter.onChange = { [weak self] in self?.render() }
        render()
        Task { await presenter.onAppear() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = tableView.bounds.width
        guard width > 0, width != lastFooterWidth else { return }
        lastFooterWidth = width
        updateTableHeaderIfNeeded()
        updateTableFooter()
    }

    private func styleView() {
        view.backgroundColor = .app.background
        headerContainerView.backgroundColor = .app.background
        tableView.backgroundColor = .app.background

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
    }

    private func setupHeader() {
        backButton.onTap = { [weak self] in self?.onBack() }
        headerStackView.setCustomSpacing(AppMetrics.sm, after: titleRowStackView)

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        spacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        titleRowStackView.addArrangedSubview(spacer)
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.prefetchDataSource = self
        tableView.backgroundColor = .app.background
        tableView.separatorStyle = .singleLine
        tableView.separatorColor = .app.border
        tableView.separatorInset = .zero
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 160
        tableView.allowsSelection = false
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 40, right: 0)
        tableView.register(
            UINib(nibName: "ReviewCardTableViewCell", bundle: nil),
            forCellReuseIdentifier: ReviewCardTableViewCell.reuseIdentifier
        )
        refreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func render() {
        updateHeader()
        updateTableHeaderIfNeeded()
        updateTableFooter()
        tableView.reloadData()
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

    private func updateTableHeaderIfNeeded() {
        let width = tableView.bounds.width
        guard width > 0 else { return }

        let bannerMessage = presenter.banner
        if width == headerWidth, bannerMessage == headerBannerMessage, let summaryCard {
            summaryCard.configure(
                movie: presenter.movie,
                reviewCount: max(presenter.totalResults, 0)
            )
            return
        }

        headerWidth = width
        headerBannerMessage = bannerMessage

        let wrapper = UIView()
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = AppMetrics.lg
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(
            top: AppMetrics.md,
            left: 0,
            bottom: AppMetrics.md,
            right: 0
        )

        if let bannerMessage {
            let banner = InfoBannerView(message: bannerMessage, accent: .app.secondary) { [weak self] in
                self?.presenter.dismissBanner()
            }
            stack.addArrangedSubview(banner)
        }

        let card = ReviewsSummaryCardView(
            movie: presenter.movie,
            reviewCount: max(presenter.totalResults, 0)
        )
        card.heightAnchor.constraint(equalToConstant: 124).isActive = true
        stack.addArrangedSubview(card)
        summaryCard = card

        let size = stack.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        stack.frame = CGRect(x: 0, y: 0, width: width, height: size.height)
        wrapper.addSubview(stack)
        wrapper.frame = CGRect(x: 0, y: 0, width: width, height: size.height)
        tableView.tableHeaderView = wrapper
    }

    private func updateTableFooter() {
        let width = tableView.bounds.width
        guard width > 0 else { return }

        switch presenter.state {
        case .loading:
            let stack = UIStackView()
            stack.axis = .vertical
            stack.alignment = .fill
            stack.spacing = AppMetrics.md
            for _ in 0..<3 {
                stack.addArrangedSubview(SkeletonBlockView(height: 150))
            }
            setTableFooter(stack: stack, width: width, topPadding: 0)

        case .error(let message):
            let card = StateCardView(
                kind: .error,
                title: "Couldn't load reviews",
                message: message
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }
            setTableFooter(contentView: card, width: width, topPadding: 0)

        case .empty:
            let card = StateCardView(
                kind: .empty,
                title: "No reviews yet",
                message: "Nobody has reviewed \(presenter.movie.title) on TMDB. Check back later."
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }
            setTableFooter(contentView: card, width: width, topPadding: 0)

        case .loaded:
            switch presenter.footer {
            case .none:
                tableView.tableFooterView = nil
            case .loading:
                setTableFooter(
                    contentView: FooterLoadingView(label: "Loading more reviews"),
                    width: width,
                    topPadding: AppMetrics.lg
                )
            case .error(let message):
                let footer = InlineRetryFooterView(
                    message: message,
                    accent: .app.secondary
                ) { [weak self] in
                    Task { await self?.presenter.retryFooter() }
                }
                setTableFooter(contentView: footer, width: width, topPadding: AppMetrics.lg)
            case .end:
                let endView = UIStackView()
                endView.axis = .vertical
                endView.alignment = .fill
                endView.spacing = 6

                let line = UIView()
                line.translatesAutoresizingMaskIntoConstraints = false
                line.backgroundColor = .app.border
                line.heightAnchor.constraint(equalToConstant: 1).isActive = true
                endView.addArrangedSubview(line)

                let label = UILabel()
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
                endView.addArrangedSubview(label)
                setTableFooter(stack: endView, width: width, topPadding: AppMetrics.lg)
            }
        }
    }

    private func setTableFooter(contentView: UIView, width: CGFloat, topPadding: CGFloat) {
        let stack = UIStackView(arrangedSubviews: [contentView])
        stack.axis = .vertical
        stack.alignment = .fill
        setTableFooter(stack: stack, width: width, topPadding: topPadding)
    }

    private func setTableFooter(stack: UIStackView, width: CGFloat, topPadding: CGFloat) {
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: topPadding, left: 0, bottom: 0, right: 0)

        let size = stack.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        stack.frame = CGRect(x: 0, y: 0, width: width, height: size.height)

        let wrapper = UIView(frame: CGRect(x: 0, y: 0, width: width, height: size.height))
        wrapper.addSubview(stack)
        tableView.tableFooterView = wrapper
    }

    private func loadMoreIfNeeded(at indexPath: IndexPath) {
        guard presenter.state == .loaded,
              presenter.reviews.indices.contains(indexPath.row) else { return }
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
        guard presenter.state == .loaded else { return 0 }
        return presenter.reviews.count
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
            self.tableView.beginUpdates()
            self.tableView.endUpdates()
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

//
//  MovieDetailVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class IntrinsicTableView: UITableView {
    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: contentSize.height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if abs(bounds.height - contentSize.height) > 0.5 {
            invalidateIntrinsicContentSize()
        }
    }
}

final class MovieDetailVC: UIViewController {
    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var backdropImageView: CachedImageView!
    @IBOutlet private weak var backdropHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var contentStackView: UIStackView!
    @IBOutlet private weak var bannerContainerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var taglineLabel: UILabel!
    @IBOutlet private weak var metaLabel: UILabel!
    @IBOutlet private weak var genresContainerView: UIView!
    @IBOutlet private weak var detailRetryContainerView: UIView!
    @IBOutlet private weak var statsCardView: UIView!
    @IBOutlet private weak var starsStackView: UIStackView!
    @IBOutlet private weak var scoreTitleLabel: UILabel!
    @IBOutlet private weak var votesLabel: UILabel!
    @IBOutlet private weak var statusCardView: UIView!
    @IBOutlet private weak var statusTitleLabel: UILabel!
    @IBOutlet private weak var statusValueLabel: UILabel!
    @IBOutlet private weak var synopsisHeaderView: SectionHeaderView!
    @IBOutlet private weak var synopsisCardView: UIView!
    @IBOutlet private weak var synopsisLabel: UILabel!
    @IBOutlet private weak var synopsisToggleButton: PressableButton!
    @IBOutlet private weak var trailerHeaderView: SectionHeaderView!
    @IBOutlet private weak var trailerCardView: UIView!
    @IBOutlet private weak var trailerImageView: CachedImageView!
    @IBOutlet private weak var trailerOverlayView: UIView!
    @IBOutlet private weak var trailerWatchLabel: UILabel!
    @IBOutlet private weak var trailerNameLabel: UILabel!
    @IBOutlet private weak var trailerPlayImageView: UIImageView!
    @IBOutlet private weak var trailerMessageContainerView: UIView!
    @IBOutlet private weak var reviewsHeaderView: SectionHeaderView!
    @IBOutlet private weak var reviewsMessageContainerView: UIView!
    @IBOutlet private weak var reviewsTableView: IntrinsicTableView!
    @IBOutlet private weak var allReviewsButton: PressableButton!
    @IBOutlet private weak var headerContainerView: UIView!
    @IBOutlet private weak var backButton: BackButtonView!

    private let presenter: MovieDetailPresenter
    private let onBack: () -> Void
    private let refreshControl = UIRefreshControl()
    private var previewReviews: [Review] = []
    private let genresScrollView = UIScrollView()
    private let genresStackView = UIStackView()
    private var bannerView: InfoBannerView?
    private var currentBannerMessage: String?
    private var currentDetailError: String?

    init(presenter: MovieDetailPresenter, onBack: @escaping () -> Void) {
        self.presenter = presenter
        self.onBack = onBack
        super.init(nibName: "MovieDetailVC", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        styleView()
        setupScrollView()
        setupBackdrop()
        setupHeader()
        setupGenres()
        setupStats()
        setupSynopsis()
        setupTrailer()
        setupReviews()
        presenter.onChange = { [weak self] in self?.render() }
        render()
        Task { await presenter.onAppear() }
    }

    private func styleView() {
        view.backgroundColor = .app.background
        contentStackView.backgroundColor = .clear
        headerContainerView.backgroundColor = UIColor.app.background.withAlphaComponent(0.10)

        titleLabel.font = .app.display
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        taglineLabel.font = italicFont(from: .app.bodyMedium)
        taglineLabel.textColor = .app.secondary
        taglineLabel.numberOfLines = 0

        metaLabel.font = .app.meta
        metaLabel.textColor = .app.textSecondary
        metaLabel.numberOfLines = 1

        detailRetryContainerView.isHidden = true
        bannerContainerView.isHidden = true
    }

    private func setupScrollView() {
        scrollView.delegate = self
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        refreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        scrollView.refreshControl = refreshControl
    }

    private func setupBackdrop() {
        backdropImageView.contentMode = .scaleAspectFill
        backdropImageView.clipsToBounds = true
    }

    private func setupHeader() {
        backButton.onTap = { [weak self] in self?.onBack() }
    }

    private func setupGenres() {
        genresContainerView.clipsToBounds = true

        genresScrollView.translatesAutoresizingMaskIntoConstraints = false
        genresScrollView.showsHorizontalScrollIndicator = false
        genresScrollView.showsVerticalScrollIndicator = false
        genresScrollView.alwaysBounceVertical = false
        genresScrollView.alwaysBounceHorizontal = true
        genresContainerView.addSubview(genresScrollView)

        genresStackView.translatesAutoresizingMaskIntoConstraints = false
        genresStackView.axis = .horizontal
        genresStackView.alignment = .center
        genresStackView.spacing = AppMetrics.sm
        genresScrollView.addSubview(genresStackView)

        NSLayoutConstraint.activate([
            genresScrollView.topAnchor.constraint(equalTo: genresContainerView.topAnchor),
            genresScrollView.leadingAnchor.constraint(equalTo: genresContainerView.leadingAnchor),
            genresScrollView.trailingAnchor.constraint(equalTo: genresContainerView.trailingAnchor),
            genresScrollView.bottomAnchor.constraint(equalTo: genresContainerView.bottomAnchor),

            genresStackView.topAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.topAnchor),
            genresStackView.leadingAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.leadingAnchor),
            genresStackView.bottomAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.bottomAnchor),
            genresStackView.trailingAnchor.constraint(equalTo: genresScrollView.contentLayoutGuide.trailingAnchor),
            genresStackView.heightAnchor.constraint(equalTo: genresScrollView.frameLayoutGuide.heightAnchor)
        ])
    }

    private func setupStats() {
        statsCardView.appSurface(.app.surface)
        statusCardView.appSurface(.app.primary, border: nil)

        scoreTitleLabel.font = .app.meta
        scoreTitleLabel.textColor = .app.textSecondary
        votesLabel.font = .app.meta
        votesLabel.textColor = .app.textPrimary
        votesLabel.adjustsFontSizeToFitWidth = true
        votesLabel.minimumScaleFactor = 0.7

        statusTitleLabel.attributedText = NSAttributedString(
            string: "STATUS",
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.white,
                .kern: 1.2
            ]
        )
        statusValueLabel.font = .app.cardTitle
        statusValueLabel.textColor = .white
        statusValueLabel.numberOfLines = 2
        statusValueLabel.adjustsFontSizeToFitWidth = true
        statusValueLabel.minimumScaleFactor = 0.8

        starsStackView.axis = .horizontal
        starsStackView.alignment = .center
        starsStackView.distribution = .fillEqually
        starsStackView.spacing = 4
        starsStackView.isAccessibilityElement = true
    }

    private func setupSynopsis() {
        synopsisHeaderView.configure(title: "Synopsis")
        synopsisCardView.appSurface(.app.inactiveSurface, border: nil)
        synopsisLabel.font = .app.body
        synopsisLabel.textColor = .app.disabledBackground
        synopsisLabel.numberOfLines = 5
        synopsisToggleButton.contentHorizontalAlignment = .leading
        synopsisToggleButton.setTitleColor(.app.disabledBackground, for: .normal)
    }

    private func setupTrailer() {
        trailerHeaderView.configure(title: "Trailer", trailing: "YouTube")
        trailerCardView.layer.cornerRadius = AppMetrics.radiusCard
        trailerCardView.layer.cornerCurve = .continuous
        trailerCardView.clipsToBounds = true
        trailerCardView.isUserInteractionEnabled = true
        trailerImageView.contentMode = .scaleAspectFill
        trailerImageView.clipsToBounds = true
        trailerOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.40)

        trailerWatchLabel.attributedText = NSAttributedString(
            string: "WATCH TRAILER",
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.white,
                .kern: 1.2
            ]
        )
        trailerNameLabel.font = .app.cardTitle
        trailerNameLabel.textColor = .white
        trailerNameLabel.numberOfLines = 2

        trailerPlayImageView.image = UIImage(
            systemName: "play.circle.fill",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 28, weight: .semibold)
        )
        trailerPlayImageView.tintColor = .white
        trailerPlayImageView.contentMode = .center

        let tap = UITapGestureRecognizer(target: self, action: #selector(trailerTapped))
        trailerCardView.addGestureRecognizer(tap)
        trailerMessageContainerView.isHidden = true
    }

    private func setupReviews() {
        reviewsHeaderView.configure(title: "Reviews", trailing: "—")
        reviewsTableView.dataSource = self
        reviewsTableView.delegate = self
        reviewsTableView.register(
            UINib(nibName: "ReviewCardTableViewCell", bundle: nil),
            forCellReuseIdentifier: ReviewCardTableViewCell.reuseIdentifier
        )
        reviewsTableView.rowHeight = UITableView.automaticDimension
        reviewsTableView.estimatedRowHeight = 160
        reviewsTableView.separatorStyle = .singleLine
        reviewsTableView.separatorColor = .app.border
        reviewsTableView.separatorInset = .zero
        reviewsTableView.backgroundColor = .app.background
        reviewsTableView.isScrollEnabled = false
        reviewsTableView.allowsSelection = false
        reviewsTableView.tableFooterView = UIView()
        reviewsTableView.isHidden = true

        styleAllReviewsButton()
        allReviewsButton.isHidden = true
    }

    private func styleAllReviewsButton() {
        var configuration = UIButton.Configuration.plain()
        configuration.title = "ALL REVIEWS"
        configuration.baseForegroundColor = .app.secondary
        configuration.contentInsets = NSDirectionalEdgeInsets(
            top: 10,
            leading: 16,
            bottom: 10,
            trailing: 16
        )
        configuration.background.cornerRadius = AppMetrics.radiusLarge
        configuration.background.strokeColor = UIColor.app.secondary
        configuration.background.strokeWidth = AppMetrics.border
        configuration.background.backgroundColor = .clear
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
            incoming in
            var outgoing = incoming
            outgoing.font = .app.label
            return outgoing
        }
        allReviewsButton.configuration = configuration
    }

    private func italicFont(from font: UIFont) -> UIFont {
        guard let descriptor = font.fontDescriptor.withSymbolicTraits(.traitItalic) else {
            return font
        }
        return UIFont(descriptor: descriptor, size: font.pointSize)
    }

    private func render() {
        updateBackdrop()
        updateBanner()
        updateTitleBlock()
        updateDetailRetry()
        updateStats()
        updateSynopsis()
        updateTrailer()
        updateReviews()
    }

    private func updateBackdrop() {
        backdropImageView.imageURL = presenter.backdropURL
    }

    private func updateBanner() {
        guard let message = presenter.banner else {
            bannerView?.removeFromSuperview()
            bannerView = nil
            currentBannerMessage = nil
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

    private func updateTitleBlock() {
        titleLabel.text = presenter.title
        if let tagline = presenter.tagline {
            taglineLabel.text = "“\(tagline)”"
            taglineLabel.isHidden = false
        } else {
            taglineLabel.text = nil
            taglineLabel.isHidden = true
        }
        metaLabel.text = presenter.metaLine

        genresStackView.arrangedSubviews.forEach {
            genresStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let genres = presenter.genres
        genresContainerView.isHidden = genres.isEmpty
        for genre in genres {
            genresStackView.addArrangedSubview(
                InfoChipView(text: genre.name, accent: .app.textPrimary)
            )
        }
    }

    private func updateDetailRetry() {
        let errorMessage: String?
        if case .failed(let message) = presenter.detailState {
            errorMessage = message
        } else {
            errorMessage = nil
        }
        guard errorMessage != currentDetailError else { return }
        currentDetailError = errorMessage

        detailRetryContainerView.subviews.forEach { $0.removeFromSuperview() }
        guard let errorMessage else {
            detailRetryContainerView.isHidden = true
            return
        }

        detailRetryContainerView.isHidden = false
        let footer = InlineRetryFooterView(
            message: errorMessage,
            accent: .app.secondary
        ) { [weak self] in
            Task { await self?.presenter.retryDetail() }
        }
        footer.translatesAutoresizingMaskIntoConstraints = false
        detailRetryContainerView.addSubview(footer)
        NSLayoutConstraint.activate([
            footer.topAnchor.constraint(equalTo: detailRetryContainerView.topAnchor),
            footer.leadingAnchor.constraint(equalTo: detailRetryContainerView.leadingAnchor),
            footer.trailingAnchor.constraint(equalTo: detailRetryContainerView.trailingAnchor),
            footer.bottomAnchor.constraint(equalTo: detailRetryContainerView.bottomAnchor)
        ])
    }

    private func updateStats() {
        let filledStars = presenter.filledStars
        let configuration = UIImage.SymbolConfiguration(pointSize: 20)
        for (index, view) in starsStackView.arrangedSubviews.enumerated() {
            guard let starView = view as? UIImageView else { continue }
            let isFilled = index < filledStars
            starView.image = UIImage(
                systemName: isFilled ? "star.fill" : "star",
                withConfiguration: configuration
            )
            starView.tintColor = isFilled ? .app.primary : .app.inactiveSurface
            starView.contentMode = .center
        }
        starsStackView.accessibilityLabel = "Rating \(TextFormatting.rating(presenter.score))"
        scoreTitleLabel.text = TextFormatting.rating(presenter.score)
        votesLabel.text = presenter.votesText
        statusValueLabel.text = presenter.statusText
    }

    private func updateSynopsis() {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 5
        synopsisLabel.attributedText = NSAttributedString(
            string: presenter.overview,
            attributes: [
                .font: UIFont.app.body,
                .foregroundColor: UIColor.app.disabledBackground,
                .paragraphStyle: paragraph
            ]
        )
        synopsisLabel.numberOfLines = presenter.isSynopsisExpanded ? 0 : 5

        synopsisToggleButton.isHidden = !presenter.canExpandSynopsis
        if presenter.canExpandSynopsis {
            let title = presenter.isSynopsisExpanded ? "SHOW LESS" : "READ FULL SYNOPSIS"
            synopsisToggleButton.setAttributedTitle(
                NSAttributedString(
                    string: title,
                    attributes: [
                        .font: UIFont.app.label,
                        .foregroundColor: UIColor.app.disabledBackground,
                        .kern: 1.2
                    ]
                ),
                for: .normal
            )
        } else {
            synopsisToggleButton.setAttributedTitle(nil, for: .normal)
        }
    }

    private func updateTrailer() {
        switch presenter.trailerState {
        case .loading:
            trailerCardView.isHidden = true
            trailerMessageContainerView.isHidden = false
            embedInTrailerMessage(SkeletonBlockView(height: 92))

        case .available(let trailer):
            trailerCardView.isHidden = false
            trailerMessageContainerView.isHidden = true
            trailerMessageContainerView.subviews.forEach { $0.removeFromSuperview() }
            trailerImageView.imageURL = trailer.thumbnailURL
            trailerNameLabel.text = trailer.name
            trailerCardView.accessibilityLabel = "Play trailer: \(trailer.name)"

        case .unavailable:
            trailerCardView.isHidden = true
            trailerMessageContainerView.isHidden = false
            embedInTrailerMessage(makeTrailerUnavailableView())

        case .failed(let message):
            trailerCardView.isHidden = true
            trailerMessageContainerView.isHidden = false
            let footer = InlineRetryFooterView(
                message: message,
                accent: .app.secondary
            ) { [weak self] in
                Task { await self?.presenter.retryTrailer() }
            }
            embedInTrailerMessage(footer)
        }
    }

    private func embedInTrailerMessage(_ child: UIView) {
        trailerMessageContainerView.subviews.forEach { $0.removeFromSuperview() }
        child.translatesAutoresizingMaskIntoConstraints = false
        trailerMessageContainerView.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: trailerMessageContainerView.topAnchor),
            child.leadingAnchor.constraint(equalTo: trailerMessageContainerView.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: trailerMessageContainerView.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: trailerMessageContainerView.bottomAnchor)
        ])
    }

    private func makeTrailerUnavailableView() -> UIView {
        let container = UIView()
        container.appSurface(.app.surface)

        let iconView = UIImageView(
            image: UIImage(
                systemName: "video.slash",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
            )
        )
        iconView.tintColor = .app.textSecondary
        iconView.contentMode = .center

        let label = UILabel()
        label.font = .app.meta
        label.textColor = .app.textSecondary
        label.text = "No trailer available for this title."
        label.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [iconView, label])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = AppMetrics.sm

        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: AppMetrics.lg),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: AppMetrics.lg),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -AppMetrics.lg),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -AppMetrics.lg)
        ])

        return container
    }

    private func updateReviews() {
        reviewsHeaderView.configure(title: "Reviews", trailing: presenter.reviewTotalText)

        switch presenter.reviewsState {
        case .loading:
            reviewsTableView.isHidden = true
            allReviewsButton.isHidden = true
            reviewsMessageContainerView.isHidden = false
            let stack = UIStackView(arrangedSubviews: [
                SkeletonBlockView(height: 120),
                SkeletonBlockView(height: 120)
            ])
            stack.axis = .vertical
            stack.alignment = .fill
            stack.spacing = AppMetrics.md
            embedInReviewsMessage(stack)

        case .empty:
            reviewsTableView.isHidden = true
            allReviewsButton.isHidden = true
            reviewsMessageContainerView.isHidden = false
            embedInReviewsMessage(
                makeMessageCard("No reviews yet. TMDB has nothing from members for this title.")
            )

        case .failed(let message):
            reviewsTableView.isHidden = true
            allReviewsButton.isHidden = true
            reviewsMessageContainerView.isHidden = false
            let footer = InlineRetryFooterView(
                message: message,
                accent: .app.secondary
            ) { [weak self] in
                Task { await self?.presenter.retryReviews() }
            }
            embedInReviewsMessage(footer)

        case .loaded(let preview):
            reviewsMessageContainerView.isHidden = true
            reviewsMessageContainerView.subviews.forEach { $0.removeFromSuperview() }
            reviewsTableView.isHidden = false
            allReviewsButton.isHidden = false
            previewReviews = preview.reviews
            reviewsTableView.reloadData()
            reviewsTableView.invalidateIntrinsicContentSize()
        }
    }

    private func embedInReviewsMessage(_ child: UIView) {
        reviewsMessageContainerView.subviews.forEach { $0.removeFromSuperview() }
        child.translatesAutoresizingMaskIntoConstraints = false
        reviewsMessageContainerView.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: reviewsMessageContainerView.topAnchor),
            child.leadingAnchor.constraint(equalTo: reviewsMessageContainerView.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: reviewsMessageContainerView.trailingAnchor),
            child.bottomAnchor.constraint(equalTo: reviewsMessageContainerView.bottomAnchor)
        ])
    }

    private func makeMessageCard(_ message: String) -> UIView {
        let container = UIView()
        container.appSurface(.app.surface)

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .app.meta
        label.textColor = .app.textSecondary
        label.text = message
        label.numberOfLines = 0
        container.addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: AppMetrics.lg),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: AppMetrics.lg),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -AppMetrics.lg),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -AppMetrics.lg)
        ])

        return container
    }

    @objc private func trailerTapped() {
        guard case .available(let trailer) = presenter.trailerState else { return }
        let controller = TrailerVC(trailer: trailer)
        present(controller, animated: true)
    }

    @IBAction func synopsisToggleTapped(_ sender: Any) {
        presenter.toggleSynopsis()
    }

    @IBAction func allReviewsTapped(_ sender: Any) {
        presenter.openReviews()
    }

    @objc private func didPullRefresh(_ sender: UIRefreshControl) {
        Task { [weak self] in
            await self?.presenter.refresh()
            sender.endRefreshing()
        }
    }
}

extension MovieDetailVC: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        if offsetY < 0 {
            let pull = -offsetY
            backdropHeightConstraint.constant = 320 + pull
            backdropImageView.transform = CGAffineTransform(translationX: 0, y: -pull)
        } else {
            if backdropHeightConstraint.constant != 320 {
                backdropHeightConstraint.constant = 320
            }
            if !backdropImageView.transform.isIdentity {
                backdropImageView.transform = .identity
            }
        }
        let isScrolled = offsetY > 1
        headerContainerView.backgroundColor = UIColor.app.background.withAlphaComponent(
            isScrolled ? 0.80 : 0.10
        )
    }
}

extension MovieDetailVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        previewReviews.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ReviewCardTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? ReviewCardTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(review: previewReviews[indexPath.row])
        cell.onHeightChange = { [weak self] in
            guard let self else { return }
            self.reviewsTableView.beginUpdates()
            self.reviewsTableView.endUpdates()
            self.reviewsTableView.invalidateIntrinsicContentSize()
        }
        return cell
    }
}

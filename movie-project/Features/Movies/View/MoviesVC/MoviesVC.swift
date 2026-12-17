//
//  MoviesVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

private final class MoviesFooterView: UICollectionReusableView {
    static let reuseIdentifier = "MoviesFooterView"

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    func configure(
        footer: MoviesFooter,
        pageInfo: String?,
        onRetry: @escaping () -> Void
    ) {
        subviews.forEach { $0.removeFromSuperview() }

        switch footer {
        case .none:
            break
        case .loading:
            embed(FooterLoadingView())
        case .error(let message):
            embed(
                InlineRetryFooterView(
                    message: message,
                    accent: .app.secondary,
                    onRetry: onRetry
                )
            )
        case .end:
            embed(makeEndView(pageInfo: pageInfo))
        }
    }

    private func embed(_ child: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: topAnchor),
            child.leadingAnchor.constraint(equalTo: leadingAnchor),
            child.trailingAnchor.constraint(equalTo: trailingAnchor),
            child.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func makeEndView(pageInfo: String?) -> UIView {
        let container = UIView()
        let line = UIView()
        let label = UILabel()
        let stack = UIStackView(arrangedSubviews: [line, label])

        line.translatesAutoresizingMaskIntoConstraints = false
        line.backgroundColor = .app.border

        let suffix = pageInfo.map { " · \($0.lowercased())" } ?? ""
        label.attributedText = NSAttributedString(
            string: "END OF RESULTS\(suffix)",
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.app.textSecondary,
                .kern: 1.4
            ]
        )
        label.textAlignment = .center
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)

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
}

final class MoviesVC: UIViewController {
    @IBOutlet private weak var headerContainerView: UIView!
    @IBOutlet private weak var headerStackView: UIStackView!
    @IBOutlet private weak var backButton: BackButtonView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var chipSectionView: ChipSectionView!
    @IBOutlet private weak var pageInfoLabel: UILabel!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var stateStackView: UIStackView!

    private let presenter: MoviesPresenter
    private let onBack: () -> Void
    private let refreshControl = UIRefreshControl()
    private var bannerView: InfoBannerView?
    private var currentBannerMessage: String?

    init(presenter: MoviesPresenter, onBack: @escaping () -> Void) {
        self.presenter = presenter
        self.onBack = onBack
        super.init(nibName: "MoviesVC", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        styleView()
        setupHeader()
        setupCollectionView()
        presenter.onChange = { [weak self] in self?.render() }
        render()
        Task { await presenter.onAppear() }
    }

    private func styleView() {
        view.backgroundColor = .app.background
        headerContainerView.backgroundColor = .app.background
        collectionView.backgroundColor = .app.background

        titleLabel.font = .app.display
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        subtitleLabel.font = .app.body
        subtitleLabel.textColor = .app.textSecondary
        subtitleLabel.numberOfLines = 0

        pageInfoLabel.font = .app.label
        pageInfoLabel.textColor = .app.textSecondary
        pageInfoLabel.textAlignment = .right
        pageInfoLabel.numberOfLines = 1
    }

    private func setupHeader() {
        backButton.onTap = { [weak self] in self?.onBack() }
        headerStackView.setCustomSpacing(AppMetrics.sm, after: titleLabel)
        headerStackView.setCustomSpacing(AppMetrics.lg, after: subtitleLabel)
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.prefetchDataSource = self
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.register(
            UINib(nibName: "PosterCardCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: PosterCardCollectionViewCell.reuseIdentifier
        )
        collectionView.register(
            MoviesFooterView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: MoviesFooterView.reuseIdentifier
        )
        refreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }

    private func render() {
        updateHeader()
        updateChips()
        updateBanner()
        renderState()
    }

    private func updateHeader() {
        titleLabel.text = presenter.selectedGenre.name
        subtitleLabel.text = "Movies · Genre #\(presenter.selectedGenre.id)"

        if let pageInfo = presenter.pageInfo {
            pageInfoLabel.attributedText = NSAttributedString(
                string: pageInfo,
                attributes: [
                    .font: UIFont.app.label,
                    .foregroundColor: UIColor.app.textSecondary,
                    .kern: 1.2
                ]
            )
            pageInfoLabel.isHidden = false
        } else {
            pageInfoLabel.attributedText = nil
            pageInfoLabel.isHidden = true
        }
    }

    private func updateChips() {
        let genreChip = FilterChipView(
            title: presenter.selectedGenre.name,
            systemImage: "line.3.horizontal.decrease",
            isSelected: true
        ) { [weak self] in
            self?.presentGenreSheet()
        }

        let sortChip = FilterChipView(
            title: presenter.sort.title,
            systemImage: "arrow.up.arrow.down",
            isSelected: presenter.sort != .popular
        ) { [weak self] in
            self?.presentSortSheet()
        }

        chipSectionView.configure(chips: [genreChip, sortChip], onReset: nil)
    }

    private func updateBanner() {
        guard let message = presenter.banner else {
            bannerView?.removeFromSuperview()
            bannerView = nil
            currentBannerMessage = nil
            return
        }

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
        headerStackView.addArrangedSubview(banner)
        bannerView = banner
        currentBannerMessage = message
    }

    private func renderState() {
        switch presenter.state {
        case .loading:
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showLoadingSkeletons()

        case .error(let message):
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .error,
                title: "Couldn't load movies",
                message: message
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .empty:
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .empty,
                title: "Nothing here yet",
                message: "TMDB has no movies for \(presenter.selectedGenre.name) with this sort. Try another sort or genre."
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .loaded:
            stateStackView.isHidden = true
            clearStateStack()
            collectionView.isHidden = false
            collectionView.reloadData()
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
        for _ in 0..<2 {
            let row = UIStackView()
            row.axis = .horizontal
            row.alignment = .fill
            row.distribution = .fillEqually
            row.spacing = AppMetrics.gridSpacing
            for _ in 0..<2 {
                row.addArrangedSubview(SkeletonBlockView(height: 240))
            }
            stateStackView.addArrangedSubview(row)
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

    private func presentGenreSheet() {
        let genres = presenter.allGenres
        let selectedIndex = genres.firstIndex(where: { $0.id == presenter.selectedGenre.id })
        let sheet = BottomSheetVC(
            title: "Select Genre",
            options: genres.map(\.name),
            selectedIndex: selectedIndex,
            onApply: { [weak self] index in
                guard let self, let index, genres.indices.contains(index) else { return }
                let genre = genres[index]
                Task { await self.presenter.selectGenre(genre) }
            }
        )
        present(sheet, animated: true)
    }

    private func presentSortSheet() {
        let sorts = MovieSort.allCases
        let selectedIndex = sorts.firstIndex(of: presenter.sort)
        let sheet = BottomSheetVC(
            title: "Select Sort",
            options: sorts.map(\.title),
            selectedIndex: selectedIndex,
            onApply: { [weak self] index in
                guard let self, let index, sorts.indices.contains(index) else { return }
                let sort = sorts[index]
                Task { await self.presenter.selectSort(sort) }
            }
        )
        present(sheet, animated: true)
    }

    @objc private func didPullRefresh(_ sender: UIRefreshControl) {
        Task { [weak self] in
            await self?.presenter.refresh()
            sender.endRefreshing()
        }
    }
}

extension MoviesVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        presenter.movies.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PosterCardCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? PosterCardCollectionViewCell else {
            return UICollectionViewCell()
        }
        cell.configure(movie: presenter.movies[indexPath.item])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionFooter,
              let footer = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: MoviesFooterView.reuseIdentifier,
                  for: indexPath
              ) as? MoviesFooterView else {
            return UICollectionReusableView()
        }
        footer.configure(
            footer: presenter.footer,
            pageInfo: presenter.pageInfo
        ) { [weak self] in
            Task { await self?.presenter.retryFooter() }
        }
        return footer
    }
}

extension MoviesVC: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let horizontal = AppMetrics.xl * 2 + AppMetrics.gridSpacing
        let width = floor(max((collectionView.bounds.width - horizontal) / 2, 0))
        let height = width * 306 / 232
        return CGSize(width: width, height: ceil(height))
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(
            top: AppMetrics.md,
            left: AppMetrics.xl,
            bottom: AppMetrics.md,
            right: AppMetrics.xl
        )
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        AppMetrics.xl
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        AppMetrics.gridSpacing
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForFooterInSection section: Int
    ) -> CGSize {
        guard presenter.state == .loaded else { return .zero }
        let height: CGFloat
        switch presenter.footer {
        case .none:
            return .zero
        case .loading:
            height = 52
        case .error:
            height = 84
        case .end:
            height = 44
        }
        return CGSize(width: collectionView.bounds.width, height: height)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard presenter.movies.indices.contains(indexPath.item) else { return }
        presenter.open(presenter.movies[indexPath.item])
    }
}

extension MoviesVC: UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        for indexPath in indexPaths where presenter.movies.indices.contains(indexPath.item) {
            let movie = presenter.movies[indexPath.item]
            Task { [weak self] in
                await self?.presenter.onAppear(of: movie)
            }
        }
    }
}

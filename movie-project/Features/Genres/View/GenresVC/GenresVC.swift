//
//  GenresVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class GenresVC: UIViewController {
    @IBOutlet private weak var headerContainerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var badgeContainerView: UIView!
    @IBOutlet private weak var badgeLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var chipSectionView: ChipSectionView!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var stateStackView: UIStackView!

    private let presenter: GenresPresenter
    private let collectionRefreshControl = UIRefreshControl()
    private let tableRefreshControl = UIRefreshControl()
    private var bannerView: InfoBannerView?
    private var currentBannerMessage: String?

    init(presenter: GenresPresenter) {
        self.presenter = presenter
        super.init(nibName: "GenresVC", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        styleView()
        setupCollectionView()
        setupTableView()
        presenter.onChange = { [weak self] in self?.render() }
        render()
        Task { await presenter.onAppear() }
    }

    private func styleView() {
        view.backgroundColor = .app.background
        headerContainerView.backgroundColor = .app.background
        collectionView.backgroundColor = .app.background
        tableView.backgroundColor = .app.background

        titleLabel.font = .app.display
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        badgeContainerView.backgroundColor = .app.inactiveSurface
        badgeContainerView.layer.borderWidth = AppMetrics.border
        badgeContainerView.layer.borderColor = UIColor.app.border.cgColor
        badgeContainerView.layer.cornerRadius = 10
        badgeContainerView.layer.masksToBounds = true

        badgeLabel.font = .app.label
        badgeLabel.textColor = .app.textPrimary
        badgeLabel.numberOfLines = 1

        subtitleLabel.font = .app.body
        subtitleLabel.textColor = .app.textSecondary
        subtitleLabel.numberOfLines = 0

        collectionView.isHidden = true
        tableView.isHidden = true
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.register(
            UINib(nibName: "GenreTileCell", bundle: nil),
            forCellWithReuseIdentifier: GenreTileCell.reuseIdentifier
        )
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumLineSpacing = AppMetrics.gridSpacing
            layout.minimumInteritemSpacing = AppMetrics.gridSpacing
            layout.sectionInset = UIEdgeInsets(
                top: AppMetrics.md,
                left: AppMetrics.xl,
                bottom: 40,
                right: AppMetrics.xl
            )
        }
        collectionRefreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        collectionView.refreshControl = collectionRefreshControl
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 76
        tableView.contentInset = UIEdgeInsets(top: AppMetrics.sm, left: 0, bottom: 24, right: 0)
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.register(
            UINib(nibName: "GenreRowCell", bundle: nil),
            forCellReuseIdentifier: GenreRowCell.reuseIdentifier
        )
        tableRefreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        tableView.refreshControl = tableRefreshControl
    }

    private var cells: [GenreCell] {
        guard case .loaded(let cells) = presenter.state else { return [] }
        return cells
    }

    private func render() {
        updateHeader()
        updateChips()
        updateBanner()
        renderState()
    }

    private func updateHeader() {
        titleLabel.text = "Explore Genres"
        subtitleLabel.text = "Every official movie genre. Pick one to start browsing."
        let categoryLabel = presenter.categoryLabel
        badgeLabel.text = categoryLabel
        badgeContainerView.isHidden = categoryLabel == nil
    }

    private func updateChips() {
        let viewMode = presenter.viewMode
        let sortOption = presenter.sortOption

        let viewModeChip = FilterChipView(
            title: viewMode.title,
            systemImage: viewMode.symbol,
            isSelected: viewMode != .grid
        ) { [weak self] in
            self?.presentViewModeSheet()
        }

        let sortChip = FilterChipView(
            title: sortOption.title,
            systemImage: "arrow.up.arrow.down",
            isSelected: sortOption != .ascending
        ) { [weak self] in
            self?.presentSortSheet()
        }

        let resetAction: (() -> Void)? = (viewMode != .grid || sortOption != .ascending)
            ? { [weak self] in self?.presenter.resetFilters() }
            : nil

        chipSectionView.configure(chips: [viewModeChip, sortChip], onReset: resetAction)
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
        banner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: AppMetrics.sm),
            banner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppMetrics.xl),
            banner.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppMetrics.xl)
        ])
        bannerView = banner
        currentBannerMessage = message
    }

    private func renderState() {
        switch presenter.state {
        case .loading:
            collectionView.isHidden = true
            tableView.isHidden = true
            stateStackView.isHidden = false
            showLoadingSkeletons()

        case .error(let message):
            collectionView.isHidden = true
            tableView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .error,
                title: "Genre gagal keload",
                message: message
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .empty:
            collectionView.isHidden = true
            tableView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .empty,
                title: "Data Kosong",
                message: "try again in a moment."
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .loaded:
            stateStackView.isHidden = true
            clearStateStack()

            let isGrid = presenter.viewMode == .grid
            collectionView.isHidden = !isGrid
            tableView.isHidden = isGrid

            if isGrid {
                collectionView.reloadData()
            } else {
                tableView.reloadData()
            }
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
        for _ in 0..<4 {
            stateStackView.addArrangedSubview(SkeletonBlockView(height: 104))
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

    private func presentViewModeSheet() {
        let modes = GenreViewMode.allCases
        let sheet = BottomSheetVC(
            title: "Select View Mode",
            options: modes.map(\.title),
            selectedIndex: modes.firstIndex(of: presenter.viewMode),
            onApply: { [weak self] index in
                guard let self, let index else { return }
                self.presenter.applyViewMode(modes[index])
            }
        )
        present(sheet, animated: true)
    }

    private func presentSortSheet() {
        let sorts = GenreSortOption.allCases
        let sheet = BottomSheetVC(
            title: "Select Sort",
            options: sorts.map(\.title),
            selectedIndex: sorts.firstIndex(of: presenter.sortOption),
            onApply: { [weak self] index in
                guard let self, let index else { return }
                self.presenter.applySort(sorts[index])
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

extension GenresVC: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        cells.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: GenreTileCell.reuseIdentifier,
            for: indexPath
        ) as? GenreTileCell else {
            return UICollectionViewCell()
        }
        let genre = cells[indexPath.item]
        let accent: UIColor = indexPath.item.isMultiple(of: 2) ? .app.primary : .app.secondary
        cell.configure(cell: genre, accent: accent)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let horizontal = AppMetrics.xl * 2 + AppMetrics.gridSpacing
        let width = max((collectionView.bounds.width - horizontal) / 2, 0)
        return CGSize(width: width, height: 104)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        presenter.open(cells[indexPath.item])
    }

    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        let genre = cells[indexPath.item]
        Task { [weak self] in
            await self?.presenter.onAppear(of: genre)
        }
    }
}

extension GenresVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cells.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: GenreRowCell.reuseIdentifier,
            for: indexPath
        ) as? GenreRowCell else {
            return UITableViewCell()
        }
        let genre = cells[indexPath.row]
        let accent: UIColor = indexPath.row.isMultiple(of: 2) ? .app.primary : .app.secondary
        cell.configure(cell: genre, accent: accent)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        presenter.open(cells[indexPath.row])
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let genre = cells[indexPath.row]
        Task { [weak self] in
            await self?.presenter.onAppear(of: genre)
        }
    }
}

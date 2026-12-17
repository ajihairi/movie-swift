//
//  SearchVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

private final class SearchFooterView: UICollectionReusableView {
    static let reuseIdentifier = "SearchFooterView"

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    func configure(footer: SearchFooter, onRetry: @escaping () -> Void) {
        subviews.forEach { $0.removeFromSuperview() }

        switch footer {
        case .none:
            break
        case .loading:
            embed(FooterLoadingView(label: "Loading..."))
        case .error(let message):
            embed(
                InlineRetryFooterView(
                    message: message,
                    accent: .app.secondary,
                    onRetry: onRetry
                )
            )
        case .end:
            let line = UIView()
            line.translatesAutoresizingMaskIntoConstraints = false
            line.backgroundColor = .app.border
            addSubview(line)
            NSLayoutConstraint.activate([
                line.topAnchor.constraint(equalTo: topAnchor, constant: 8),
                line.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
                line.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
                line.heightAnchor.constraint(equalToConstant: 1),
                line.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
            ])
        }
    }

    private func embed(_ child: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: topAnchor),
            child.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            child.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            child.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class SearchVC: UIViewController {
    @IBOutlet private weak var headerContainerView: UIView!
    @IBOutlet private weak var headerStackView: UIStackView!
    @IBOutlet private weak var searchFieldContainerView: UIView!
    @IBOutlet private weak var bannerContainerView: UIView!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var stateStackView: UIStackView!

    private let presenter: SearchPresenter
    private let refreshControl = UIRefreshControl()
    private let searchField = SearchFieldView(placeholder: "Search movies")
    private var bannerView: InfoBannerView?
    private var currentBannerMessage: String?

    init(presenter: SearchPresenter) {
        self.presenter = presenter
        super.init(nibName: "SearchVC", bundle: nil)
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
        bannerContainerView.isHidden = true
    }

    private func setupHeader() {
        searchFieldContainerView.backgroundColor = .clear
        searchField.translatesAutoresizingMaskIntoConstraints = false
        searchFieldContainerView.addSubview(searchField)
        NSLayoutConstraint.activate([
            searchField.topAnchor.constraint(equalTo: searchFieldContainerView.topAnchor),
            searchField.leadingAnchor.constraint(equalTo: searchFieldContainerView.leadingAnchor),
            searchField.trailingAnchor.constraint(equalTo: searchFieldContainerView.trailingAnchor),
            searchField.bottomAnchor.constraint(equalTo: searchFieldContainerView.bottomAnchor)
        ])

        searchField.onTextChange = { [weak self] value in
            guard let self else { return }
            let wasEmpty = self.presenter.query.isEmpty
            self.presenter.updateQuery(value)
            if value.isEmpty, !wasEmpty {
                Task { await self.presenter.submitSearch() }
            }
        }
        searchField.onSubmit = { [weak self] _ in
            Task { [weak self] in
                await self?.presenter.submitSearch()
            }
        }
    }

    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.prefetchDataSource = self
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.register(
            UINib(nibName: "SearchPosterCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: SearchPosterCollectionViewCell.reuseIdentifier
        )
        collectionView.register(
            SearchFooterView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: SearchFooterView.reuseIdentifier
        )
        refreshControl.addTarget(self, action: #selector(didPullRefresh(_:)), for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }

    private func render() {
        updateHeader()
        updateBanner()
        renderState()
    }

    private func updateHeader() {
        if searchField.text != presenter.query {
            searchField.text = presenter.query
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
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showLoadingSkeletons()

        case .error(let message):
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .error,
                title: "Error Loading Movies",
                message: message
            ) { [weak self] in
                Task { await self?.presenter.retry() }
            }

        case .empty:
            collectionView.isHidden = true
            stateStackView.isHidden = false
            showStateCard(
                kind: .empty,
                title: "Not found",
                message: "Try another keyword."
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
        for rowIndex in 0..<3 {
            let row = UIStackView()
            row.axis = .horizontal
            row.alignment = .fill
            row.distribution = .fillEqually
            row.spacing = 0
            for columnIndex in 0..<3 {
                if rowIndex == 2, columnIndex == 2 {
                    row.addArrangedSubview(UIView())
                } else {
                    row.addArrangedSubview(SkeletonBlockView(height: 200))
                }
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
        let wrapper = UIView()
        let card = StateCardView(
            kind: kind,
            title: title,
            message: message,
            onRetry: onRetry
        )
        card.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(card)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: wrapper.topAnchor),
            card.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: AppMetrics.xl),
            card.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor, constant: -AppMetrics.xl),
            card.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor)
        ])
        stateStackView.addArrangedSubview(wrapper)
    }

    private func loadMoreIfNeeded(at indexPath: IndexPath) {
        guard presenter.movies.indices.contains(indexPath.item) else { return }
        let movie = presenter.movies[indexPath.item]
        Task { [weak self] in
            await self?.presenter.onAppear(of: movie)
        }
    }

    @objc private func didPullRefresh(_ sender: UIRefreshControl) {
        Task { [weak self] in
            await self?.presenter.refresh()
            sender.endRefreshing()
        }
    }
}

extension SearchVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        presenter.movies.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: SearchPosterCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? SearchPosterCollectionViewCell else {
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
                  withReuseIdentifier: SearchFooterView.reuseIdentifier,
                  for: indexPath
              ) as? SearchFooterView else {
            return UICollectionReusableView()
        }
        footer.configure(footer: presenter.footer) { [weak self] in
            Task { await self?.presenter.retryFooter() }
        }
        return footer
    }
}

extension SearchVC: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width / 3, height: 200)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        .zero
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        0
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
            height = 18
        }
        return CGSize(width: collectionView.bounds.width, height: height)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard presenter.movies.indices.contains(indexPath.item) else { return }
        presenter.open(presenter.movies[indexPath.item])
    }

    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        loadMoreIfNeeded(at: indexPath)
    }
}

extension SearchVC: UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        for indexPath in indexPaths {
            loadMoreIfNeeded(at: indexPath)
        }
    }
}

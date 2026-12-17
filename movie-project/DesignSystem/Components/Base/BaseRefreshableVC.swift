//
//  BaseRefreshableVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

class BaseRefreshableVC: UIViewController, UIScrollViewDelegate {
    let scrollView = UIScrollView()
    let refreshControl = UIRefreshControl()
    let headerContainer = UIView()
    let contentStack = UIStackView()

    var onRefresh: (() async -> Void)?
    var contentHorizontalPadding: CGFloat = AppMetrics.xl
    var isHeaderTranslucent = false {
        didSet {
            applyLayoutMode()
        }
    }

    private let headerHairline = UIView()
    private var scrollTopToHeader: NSLayoutConstraint?
    private var scrollTopToView: NSLayoutConstraint?
    private var baseLayoutConfigured = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.appBackground()
        setupBaseLayout()
    }

    private func setupBaseLayout() {
        guard !baseLayoutConfigured else { return }
        baseLayoutConfigured = true

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.delegate = self
        scrollView.addSubview(refreshControl)
        refreshControl.addTarget(self, action: #selector(didTriggerRefresh), for: .valueChanged)
        view.addSubview(scrollView)

        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        headerHairline.translatesAutoresizingMaskIntoConstraints = false
        headerHairline.backgroundColor = .app.border
        headerHairline.isHidden = true
        headerContainer.addSubview(headerHairline)
        view.addSubview(headerContainer)

        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = AppMetrics.xxl
        scrollView.addSubview(contentStack)

        scrollTopToHeader = scrollView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor)
        scrollTopToView = scrollView.topAnchor.constraint(equalTo: view.topAnchor)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            headerHairline.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            headerHairline.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
            headerHairline.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            headerHairline.heightAnchor.constraint(equalToConstant: 1),

            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor,
                constant: isHeaderTranslucent ? 0 : AppMetrics.md
            ),
            contentStack.leadingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.leadingAnchor,
                constant: contentHorizontalPadding
            ),
            contentStack.trailingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.trailingAnchor,
                constant: -contentHorizontalPadding
            ),
            contentStack.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                constant: -40
            )
        ])

        applyLayoutMode()
    }

    func setHeaderView(_ headerView: UIView) {
        headerContainer.subviews
            .filter { $0 !== headerHairline }
            .forEach { $0.removeFromSuperview() }
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerContainer.addSubview(headerView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: headerContainer.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
            headerView.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor)
        ])
    }

    func addContent(_ view: UIView) {
        contentStack.addArrangedSubview(view)
    }

    private func applyLayoutMode() {
        guard baseLayoutConfigured else { return }
        scrollTopToHeader?.isActive = !isHeaderTranslucent
        scrollTopToView?.isActive = isHeaderTranslucent
        scrollView.contentInsetAdjustmentBehavior = isHeaderTranslucent ? .never : .automatic
        updateHeaderAppearance()
    }

    @objc private func didTriggerRefresh() {
        Task { [weak self] in
            guard let self else { return }
            await self.onRefresh?()
            self.refreshControl.endRefreshing()
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateHeaderAppearance()
    }

    private func updateHeaderAppearance() {
        let isScrolled = scrollView.contentOffset.y > 1
        if isHeaderTranslucent {
            headerContainer.backgroundColor = UIColor.app.background.withAlphaComponent(isScrolled ? 0.80 : 0.10)
            headerHairline.isHidden = true
        } else {
            headerContainer.backgroundColor = .app.background
            headerHairline.isHidden = !isScrolled
        }
    }
}

//
//  RootTabBarController.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class RootTabBarController: UIViewController {
    private let container: AppContainer
    private let genresRoot: UIViewController
    private let searchRoot: UIViewController

    private let genresNavigationController = UINavigationController()
    private let searchNavigationController = UINavigationController()
    private let contentView = UIView()
    private let tabBarView = BottomTabBarView()
    private var selectedTab: AppTab = .genres

    private var contentBottomToTabBar: NSLayoutConstraint?
    private var contentBottomToView: NSLayoutConstraint?
    private var tabBarHeightConstraint: NSLayoutConstraint?

    init(container: AppContainer, genresRoot: UIViewController, searchRoot: UIViewController) {
        self.container = container
        self.genresRoot = genresRoot
        self.searchRoot = searchRoot
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .app.background
        setupLayout()
        setupNavigationControllers()
        setupRouter()
        setupTabBar()
        refreshTabBarVisibility(animated: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        tabBarHeightConstraint?.constant = 56 + view.safeAreaInsets.bottom
    }

    private func setupLayout() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        tabBarView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(contentView)
        view.addSubview(tabBarView)

        contentBottomToTabBar = contentView.bottomAnchor.constraint(equalTo: tabBarView.topAnchor)
        contentBottomToView = contentView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        tabBarHeightConstraint = tabBarView.heightAnchor.constraint(equalToConstant: 56)

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: view.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            tabBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabBarView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tabBarHeightConstraint!
        ])
    }

    private func setupNavigationControllers() {
        configure(genresNavigationController, root: genresRoot)
        configure(searchNavigationController, root: searchRoot)

        genresNavigationController.view.isHidden = false
        searchNavigationController.view.isHidden = true
    }

    private func configure(_ navigationController: UINavigationController, root: UIViewController) {
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.setViewControllers([root], animated: false)
        navigationController.interactivePopGestureRecognizer?.isEnabled = false

        addChild(navigationController)
        contentView.addSubview(navigationController.view)
        navigationController.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            navigationController.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            navigationController.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            navigationController.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            navigationController.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        navigationController.didMove(toParent: self)
    }

    private func setupRouter() {
        container.router.attach(navigationController: genresNavigationController)
        container.router.onPathChange = { [weak self] _ in
            self?.refreshTabBarVisibility(animated: true)
        }
    }

    private func setupTabBar() {
        tabBarView.selectedTab = selectedTab
        tabBarView.onSelectTab = { [weak self] tab in
            self?.select(tab)
        }
    }

    private func select(_ tab: AppTab) {
        guard tab != selectedTab else { return }
        selectedTab = tab

        genresNavigationController.view.isHidden = tab != .genres
        searchNavigationController.view.isHidden = tab != .search
        container.router.attach(
            navigationController: tab == .genres
                ? genresNavigationController
                : searchNavigationController
        )
        tabBarView.selectedTab = tab
        refreshTabBarVisibility(animated: false)
    }

    private func refreshTabBarVisibility(animated: Bool) {
        let shouldHide = !container.router.path.isEmpty
        tabBarView.isHidden = shouldHide
        contentBottomToTabBar?.isActive = !shouldHide
        contentBottomToView?.isActive = shouldHide

        guard animated else {
            view.layoutIfNeeded()
            return
        }

        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }
}

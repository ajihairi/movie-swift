//
//  AppRouter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

enum AppRoute: Hashable {
    case movies(genre: Genre, allGenres: [Genre])
    case detail(movie: MovieSummary)
    case reviews(movie: MovieSummary)
}

@MainActor
final class AppRouter {
    private(set) var path: [AppRoute] = []
    private weak var navigationController: UINavigationController?
    var makeViewController: ((AppRoute) -> UIViewController)?
    var onPathChange: (([AppRoute]) -> Void)?

    func attach(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }

    func push(_ route: AppRoute) {
        path.append(route)
        if let viewController = makeViewController?(route) {
            navigationController?.pushViewController(viewController, animated: true)
        }
        onPathChange?(path)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
        navigationController?.popViewController(animated: true)
        onPathChange?(path)
    }

    func popToRoot() {
        path.removeAll()
        navigationController?.popToRootViewController(animated: true)
        onPathChange?(path)
    }
}

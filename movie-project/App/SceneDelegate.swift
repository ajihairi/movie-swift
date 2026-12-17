//
//  SceneDelegate.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI
import UIKit

private final class LegacyHostingController<Content: View>: UIHostingController<Content> {
    private let onDismiss: () -> Void

    init(rootView: Content, onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
        super.init(rootView: rootView)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        onDismiss()
        completion?()
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let router = AppRouter()
        let container = AppContainer(service: MovieService(), router: router)

        router.makeViewController = { [weak container] route in
            guard let container else { return UIViewController() }

            switch route {
            case .movies(let genre, let allGenres):
                let view = MoviesBuilder.build(
                    container: container,
                    genre: genre,
                    allGenres: allGenres
                )
                return LegacyHostingController(rootView: view) {
                    container.router.pop()
                }
            case .detail(let movie):
                let view = MovieDetailBuilder.build(container: container, movie: movie)
                return LegacyHostingController(rootView: view) {
                    container.router.pop()
                }
            case .reviews(let movie):
                let view = ReviewsBuilder.build(container: container, movie: movie)
                return LegacyHostingController(rootView: view) {
                    container.router.pop()
                }
            }
        }

        let genresController = UIHostingController(
            rootView: GenresBuilder.build(container: container)
        )
        let searchController = UIHostingController(
            rootView: SearchBuilder.build(container: container)
        )
        let rootController = RootTabBarController(
            container: container,
            genresRoot: genresController,
            searchRoot: searchController
        )

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = rootController
        self.window = window
        window.makeKeyAndVisible()
    }
}

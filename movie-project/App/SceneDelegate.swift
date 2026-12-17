//
//  SceneDelegate.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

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
                return MoviesBuilder.build(
                    container: container,
                    genre: genre,
                    allGenres: allGenres
                )
            case .detail(let movie):
                return MovieDetailBuilder.build(container: container, movie: movie)
            case .reviews(let movie):
                return ReviewsBuilder.build(container: container, movie: movie)
            }
        }

        let genresController = GenresBuilder.build(container: container)
        let searchController = SearchBuilder.build(container: container)
        let rootController = RootTabBarController(
            container: container,
            genresRoot: genresController,
            searchRoot: searchController
        )

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .light
        if ProcessInfo.processInfo.arguments.contains("-debugDetail") {
            let movie = MovieSummary(
                id: 299534,
                title: "Avengers: Endgame",
                overview: "After the devastating events of Avengers: Infinity War, the universe is in ruins.",
                posterPath: "/or06FN3Dka5tukK1e9sl16pB3iy.jpg",
                backdropPath: "/7RyHsO4yDXtBv1zUU3mTpHeQ0d5.jpg",
                releaseDate: "2019-04-24",
                voteAverage: 8.3,
                voteCount: 26000
            )
            let detail = MovieDetailBuilder.build(container: container, movie: movie)
            let nav = UINavigationController(rootViewController: detail)
            nav.setNavigationBarHidden(true, animated: false)
            window.rootViewController = nav
        } else {
            window.rootViewController = rootController
        }
        self.window = window
        window.makeKeyAndVisible()
    }
}

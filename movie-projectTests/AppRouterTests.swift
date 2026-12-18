//
//  AppRouterTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
import UIKit
@testable import movie_project

@Suite(.serialized)
struct AppRouterTests {
    /// Cek push nambah route dan bikin view controller.
    @Test func pushAppendsRouteAndBuildsViewController() {
        let router = AppRouter()
        let movie = TestFixtures.movie(id: 3)
        let route = AppRoute.detail(movie: movie)
        var builtRoute: AppRoute?
        var lastPathCount = 0
        router.makeViewController = { route in
            builtRoute = route
            return UIViewController()
        }
        router.onPathChange = { path in
            lastPathCount = path.count
        }

        router.push(route)

        #expect(router.path.count == 1)
        #expect(router.path.first == route)
        #expect(builtRoute == route)
        #expect(lastPathCount == 1)
    }

    /// Cek pop hapus route terakhir.
    @Test func popRemovesLastRoute() {
        let router = AppRouter()
        let movie = TestFixtures.movie(id: 3)
        router.push(.detail(movie: movie))
        router.push(.reviews(movie: movie))
        var lastPathCount = 0
        router.onPathChange = { path in
            lastPathCount = path.count
        }

        router.pop()

        #expect(router.path.count == 1)
        #expect(lastPathCount == 1)
    }

    /// Cek pop waktu path kosong tidak melakukan apa-apa.
    @Test func popOnEmptyPathDoesNothing() {
        let router = AppRouter()
        var changeCount = 0
        router.onPathChange = { _ in changeCount += 1 }

        router.pop()

        #expect(router.path.isEmpty)
        #expect(changeCount == 0)
    }

    /// Cek popToRoot mengosongkan semua route.
    @Test func popToRootClearsPath() {
        let router = AppRouter()
        let movie = TestFixtures.movie(id: 3)
        router.push(.detail(movie: movie))
        router.push(.reviews(movie: movie))
        var lastPath: [AppRoute] = []
        router.onPathChange = { path in lastPath = path }

        router.popToRoot()

        #expect(router.path.isEmpty)
        #expect(lastPath.isEmpty)
    }

    /// Cek extension router push route yang sesuai tiap fitur.
    @Test func routerExtensionsPushExpectedRoutes() {
        let router = AppRouter()
        let genre = TestFixtures.genre(id: 28, name: "Action")
        let movie = TestFixtures.movie(id: 3)

        router.showMovies(genre: genre, allGenres: [genre])
        router.showDetail(movie)
        router.showReviews(movie)

        #expect(router.path.count == 3)
        if case .movies(let routeGenre, let allGenres) = router.path[0] {
            #expect(routeGenre == genre)
            #expect(allGenres == [genre])
        } else {
            Issue.record("Expected movies route")
        }
        #expect(router.path[1] == .detail(movie: movie))
        #expect(router.path[2] == .reviews(movie: movie))
    }
}

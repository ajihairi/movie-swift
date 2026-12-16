//
//  RootView.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct RootView: View {
    @ObservedObject var router: AppRouter
    let container: AppContainer
    @State private var selectedTab: AppTab = .genres

    var body: some View {
        tabContent
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if showsTabBar {
                    BottomTabBar(selection: $selectedTab)
                }
            }
    }

    private var showsTabBar: Bool {
        switch selectedTab {
        case .genres:
            router.path.isEmpty
        case .search:
            true
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .genres:
            NavigationStack(path: $router.path) {
                GenresBuilder.build(container: container)
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .movies(let genre, let allGenres):
                            MoviesBuilder.build(
                                container: container,
                                genre: genre,
                                allGenres: allGenres
                            )
                        case .detail(let movie):
                            MovieDetailBuilder.build(container: container, movie: movie)
                        }
                    }
            }
        case .search:
            SearchBuilder.build(container: container)
        }
    }
}

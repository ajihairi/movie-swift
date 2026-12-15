//
//  SearchView.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct SearchView: View {
    @StateObject private var presenter: SearchPresenter

    init(presenter: SearchPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }

    var body: some View {
        RefreshableScreen(
            onRefresh: {
                await presenter.refresh()
            },
            header: {
                ScreenHeader(
                    title: "Search",
                    subtitle: "Find movies and explore the grid."
                )
                .padding(.horizontal, AppMetrics.xl)
                .padding(.top, AppMetrics.md)
                .padding(.bottom, AppMetrics.md)
            },
            content: {
                StateCard(
                    kind: .empty,
                    title: "Explore",
                    message: "Search and explore grid coming soon."
                )
            }
        )
        .toolbar(.hidden, for: .navigationBar)
    }
}

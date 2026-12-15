//
//  MyApp.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

@main
struct MyApp: App {
    @StateObject private var router: AppRouter
    private let container: AppContainer

    init() {
        let router = AppRouter()
        _router = StateObject(wrappedValue: router)
        container = AppContainer(service: MovieService(), router: router)
    }

    var body: some Scene {
        WindowGroup {
            RootView(router: router, container: container)
                .preferredColorScheme(.light)
        }
    }
}

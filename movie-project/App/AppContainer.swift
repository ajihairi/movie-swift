//
//  AppContainer.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
final class AppContainer {
    let service: MovieServiceProtocol
    let router: AppRouter

    init(service: MovieServiceProtocol, router: AppRouter) {
        self.service = service
        self.router = router
    }
}

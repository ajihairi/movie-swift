//
//  SearchRouter.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
protocol SearchRouting: AnyObject {
    func showDetail(_ movie: MovieSummary)
}

extension AppRouter: SearchRouting {}

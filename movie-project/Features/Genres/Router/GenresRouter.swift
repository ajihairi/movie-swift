//
//  GenresRouter.swift
//  movie-project
//
//  Created by hamzhya on 15/12/26.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation

@MainActor
protocol GenresRouting: AnyObject {}

extension AppRouter: GenresRouting {}

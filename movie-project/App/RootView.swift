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

    var body: some View {
        GenresBuilder.build(container: container)
    }
}

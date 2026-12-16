//
//  CachedAsyncImage.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI
import UIKit

@MainActor
final class ImageCacheStore {
    static let shared = ImageCacheStore()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {
        cache.countLimit = 200
    }

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func store(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }
}

struct CachedAsyncImage: View {
    let url: URL?
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            Color.app.inactiveSurface

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else if failed {
                Image(systemName: "film")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(Color.app.textSecondary)
            } else {
                ProgressView()
                    .tint(Color.app.textSecondary)
            }
        }
        .clipped()
        .task(id: url) { await load() }
    }

    @MainActor
    private func load() async {
        guard let url else {
            image = nil
            failed = true
            return
        }

        if let cached = ImageCacheStore.shared.image(for: url) {
            image = cached
            failed = false
            return
        }

        image = nil
        failed = false

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let decoded = UIImage(data: data) else {
                failed = true
                return
            }
            ImageCacheStore.shared.store(decoded, for: url)
            image = decoded
        } catch {
            failed = true
        }
    }
}

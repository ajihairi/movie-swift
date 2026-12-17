//
//  CachedImageView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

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

final class CachedImageView: UIImageView {
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let fallbackImageView = UIImageView()
    private var loadTask: Task<Void, Never>?

    var imageURL: URL? {
        didSet {
            guard imageURL != oldValue else { return }
            load(url: imageURL)
        }
    }

    init(contentMode: UIView.ContentMode = .scaleAspectFill) {
        super.init(frame: .zero)
        self.contentMode = contentMode
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .app.inactiveSurface
        clipsToBounds = true

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.color = .app.textSecondary
        spinner.hidesWhenStopped = true

        fallbackImageView.translatesAutoresizingMaskIntoConstraints = false
        fallbackImageView.image = UIImage(
            systemName: "film",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        )
        fallbackImageView.tintColor = .app.textSecondary
        fallbackImageView.contentMode = .center
        fallbackImageView.isHidden = true

        addSubview(fallbackImageView)
        addSubview(spinner)

        NSLayoutConstraint.activate([
            fallbackImageView.topAnchor.constraint(equalTo: topAnchor),
            fallbackImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            fallbackImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            fallbackImageView.bottomAnchor.constraint(equalTo: bottomAnchor),

            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    private func load(url: URL?) {
        loadTask?.cancel()
        image = nil
        fallbackImageView.isHidden = true

        guard let url else {
            showFailure()
            return
        }

        if let cached = ImageCacheStore.shared.image(for: url) {
            show(cached)
            return
        }

        spinner.startAnimating()
        loadTask = Task { [weak self] in
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                guard !Task.isCancelled else { return }
                guard let decoded = UIImage(data: data) else {
                    self?.showFailure()
                    return
                }
                ImageCacheStore.shared.store(decoded, for: url)
                self?.show(decoded)
            } catch {
                guard !Task.isCancelled else { return }
                self?.showFailure()
            }
        }
    }

    private func show(_ image: UIImage) {
        self.image = image
        spinner.stopAnimating()
        fallbackImageView.isHidden = true
    }

    private func showFailure() {
        spinner.stopAnimating()
        image = nil
        fallbackImageView.isHidden = false
    }
}

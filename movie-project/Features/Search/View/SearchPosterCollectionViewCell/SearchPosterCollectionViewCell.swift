//
//  SearchPosterCollectionViewCell.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class SearchPosterCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "SearchPosterCollectionViewCell"

    @IBOutlet private weak var posterImageView: CachedImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .app.inactiveSurface
        contentView.backgroundColor = .app.inactiveSurface
        clipsToBounds = true
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true
        isAccessibilityElement = true
    }

    func configure(movie: MovieSummary) {
        posterImageView.imageURL = movie.posterURL
        accessibilityLabel = movie.title
    }
}

//
//  PosterCardCollectionViewCell.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class PosterCardCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "PosterCardCollectionViewCell"

    @IBOutlet private weak var posterImageView: CachedImageView!
    @IBOutlet private weak var ratingBadge: RatingBadgeView!
    @IBOutlet private weak var overlayView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var yearLabel: UILabel!
    @IBOutlet private weak var votesLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear
        contentView.backgroundColor = .clear
        contentView.layer.cornerRadius = 16
        contentView.layer.cornerCurve = .continuous
        contentView.clipsToBounds = true

        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true

        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.60)

        titleLabel.font = .app.cardTitle
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2
        titleLabel.lineBreakMode = .byTruncatingTail

        yearLabel.font = .app.metaSemibold
        yearLabel.textColor = .white
        yearLabel.numberOfLines = 1

        votesLabel.font = .app.meta
        votesLabel.textColor = .white
        votesLabel.numberOfLines = 1

        isAccessibilityElement = true
    }

    func configure(movie: MovieSummary) {
        posterImageView.imageURL = movie.posterURL
        ratingBadge.configure(value: movie.voteAverage)
        ratingBadge.isAccessibilityElement = false
        titleLabel.text = movie.title
        yearLabel.text = TextFormatting.year(movie.releaseDate)
        votesLabel.text = "\(TextFormatting.compactCount(movie.voteCount)) votes"
        accessibilityLabel = "\(movie.title), rating \(TextFormatting.rating(movie.voteAverage)), \(TextFormatting.year(movie.releaseDate))"
    }
}

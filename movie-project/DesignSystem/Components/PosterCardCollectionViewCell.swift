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

    private let posterContainer = UIView()
    private let posterImageView = CachedImageView()
    private let ratingBadge = RatingBadgeView(value: 0)
    private let titleLabel = UILabel()
    private let yearLabel = MetaLabel(text: "")
    private let dotView = DotSeparatorView()
    private let votesLabel = MetaLabel(text: "")
    private let stackView = UIStackView()
    private let metaStackView = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        posterContainer.translatesAutoresizingMaskIntoConstraints = false
        posterContainer.backgroundColor = .app.inactiveSurface
        posterContainer.layer.cornerRadius = AppMetrics.radiusCard
        posterContainer.layer.cornerCurve = .continuous
        posterContainer.layer.borderWidth = AppMetrics.border
        posterContainer.layer.borderColor = UIColor.app.border.cgColor
        posterContainer.clipsToBounds = true

        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        posterContainer.addSubview(posterImageView)
        posterContainer.addSubview(ratingBadge)

        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            posterImageView.topAnchor.constraint(equalTo: posterContainer.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: posterContainer.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: posterContainer.trailingAnchor),
            posterImageView.bottomAnchor.constraint(equalTo: posterContainer.bottomAnchor),

            ratingBadge.topAnchor.constraint(equalTo: posterContainer.topAnchor, constant: AppMetrics.sm),
            ratingBadge.leadingAnchor.constraint(equalTo: posterContainer.leadingAnchor, constant: AppMetrics.sm),

            posterContainer.heightAnchor.constraint(equalTo: posterContainer.widthAnchor, multiplier: 1.5)
        ])

        titleLabel.font = .app.cardTitle
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 2
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.heightAnchor.constraint(equalToConstant: ceil(UIFont.app.cardTitle.lineHeight * 2)).isActive = true

        metaStackView.axis = .horizontal
        metaStackView.alignment = .center
        metaStackView.spacing = 6
        metaStackView.addArrangedSubview(yearLabel)
        metaStackView.addArrangedSubview(dotView)
        metaStackView.addArrangedSubview(votesLabel)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = AppMetrics.sm
        stackView.addArrangedSubview(posterContainer)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(metaStackView)
        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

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

//
//  ReviewsSummaryCardView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class ReviewsSummaryCardView: UIView {
    private let posterContainer = UIView()
    private let posterImageView = CachedImageView()
    private let titleLabel = UILabel()
    private let scoreLabel = UILabel()
    private let maxScoreLabel = UILabel()
    private let reviewCountLabel = UILabel()
    private let scoreRow = UIStackView()
    private let textStack = UIStackView()
    private let stackView = UIStackView()

    init(movie: MovieSummary, reviewCount: Int) {
        super.init(frame: .zero)
        setupView()
        configure(movie: movie, reviewCount: reviewCount)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        appSurface(.app.surface)

        posterContainer.translatesAutoresizingMaskIntoConstraints = false
        posterContainer.layer.cornerRadius = AppMetrics.radiusSmall
        posterContainer.layer.cornerCurve = .continuous
        posterContainer.layer.borderWidth = AppMetrics.border
        posterContainer.layer.borderColor = UIColor.app.border.cgColor
        posterContainer.clipsToBounds = true

        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        posterContainer.addSubview(posterImageView)

        titleLabel.font = .app.cardTitle
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 2

        scoreLabel.font = .app.title
        scoreLabel.textColor = .app.primary

        maxScoreLabel.font = .app.meta
        maxScoreLabel.textColor = .app.textSecondary
        maxScoreLabel.text = "/ 10"

        scoreRow.axis = .horizontal
        scoreRow.alignment = .firstBaseline
        scoreRow.spacing = 4
        scoreRow.addArrangedSubview(scoreLabel)
        scoreRow.addArrangedSubview(maxScoreLabel)

        reviewCountLabel.font = .app.meta
        reviewCountLabel.textColor = .app.textSecondary
        reviewCountLabel.numberOfLines = 1
        reviewCountLabel.adjustsFontSizeToFitWidth = true

        textStack.axis = .vertical
        textStack.alignment = .leading
        textStack.spacing = 6
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(scoreRow)
        textStack.addArrangedSubview(reviewCountLabel)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = AppMetrics.md
        stackView.addArrangedSubview(posterContainer)
        stackView.addArrangedSubview(textStack)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            posterImageView.topAnchor.constraint(equalTo: posterContainer.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: posterContainer.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: posterContainer.trailingAnchor),
            posterImageView.bottomAnchor.constraint(equalTo: posterContainer.bottomAnchor),
            posterContainer.widthAnchor.constraint(equalToConstant: 64),
            posterContainer.heightAnchor.constraint(equalToConstant: 96),

            stackView.topAnchor.constraint(equalTo: topAnchor, constant: AppMetrics.md + 2),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: AppMetrics.md + 2),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -(AppMetrics.md + 2)),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -(AppMetrics.md + 2))
        ])
    }

    func configure(movie: MovieSummary, reviewCount: Int) {
        posterImageView.imageURL = movie.posterURL
        titleLabel.text = movie.title
        scoreLabel.text = TextFormatting.rating(movie.voteAverage)
        reviewCountLabel.text = "\(TextFormatting.compactCount(reviewCount)) reviews on TMDB"
        accessibilityLabel = "\(movie.title), score \(TextFormatting.rating(movie.voteAverage)), \(TextFormatting.compactCount(reviewCount)) reviews"
    }
}

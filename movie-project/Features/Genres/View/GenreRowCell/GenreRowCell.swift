//
//  GenreRowCell.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class GenreRowCell: UITableViewCell {
    static let reuseIdentifier = "GenreRowCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var backgroundImageView: CachedImageView!
    @IBOutlet private weak var overlayView: UIView!
    @IBOutlet private weak var iconContainer: UIView!
    @IBOutlet private weak var iconImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.backgroundColor = .app.textPrimary
        cardView.layer.cornerRadius = AppMetrics.radiusCard
        cardView.layer.cornerCurve = .continuous
        cardView.layer.borderWidth = AppMetrics.border
        cardView.layer.borderColor = UIColor.app.border.cgColor
        cardView.clipsToBounds = true

        backgroundImageView.contentMode = .scaleAspectFill
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.10)

        iconContainer.backgroundColor = UIColor.app.primary.withAlphaComponent(0.10)
        iconContainer.layer.cornerRadius = AppMetrics.radiusSmall
        iconContainer.layer.cornerCurve = .continuous

        iconImageView.contentMode = .center

        titleLabel.font = .app.section
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.75

        isAccessibilityElement = true
    }

    func configure(cell: GenreCell, accent: UIColor) {
        backgroundImageView.imageURL = cell.featuredImageURL
        iconImageView.image = UIImage(
            systemName: cell.symbol,
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        )
        iconImageView.tintColor = accent
        iconContainer.backgroundColor = UIColor.app.primary.withAlphaComponent(0.10)
        titleLabel.text = cell.name
        accessibilityLabel = "\(cell.name) genre"
    }
}

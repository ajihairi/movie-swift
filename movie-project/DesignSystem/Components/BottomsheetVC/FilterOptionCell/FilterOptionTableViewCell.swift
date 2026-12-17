//
//  FilterOptionTableViewCell.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class FilterOptionTableViewCell: UITableViewCell {
    static let reuseIdentifier = "FilterOptionTableViewCell"

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var radioImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        contentView.layer.cornerRadius = 8
        contentView.layer.cornerCurve = .continuous
        contentView.layer.masksToBounds = true

        titleLabel.font = .app.bodyMedium
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        radioImageView.contentMode = .center
        radioImageView.tintColor = .app.textSecondary
    }

    func configure(title: String, isSelected: Bool) {
        titleLabel.text = title
        contentView.backgroundColor = isSelected
            ? UIColor.app.primary.withAlphaComponent(0.16)
            : .clear
        radioImageView.image = UIImage(
            systemName: isSelected ? "largecircle.fill.circle" : "circle",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .regular)
        )
        radioImageView.tintColor = isSelected ? .app.primary : .app.textSecondary
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
}

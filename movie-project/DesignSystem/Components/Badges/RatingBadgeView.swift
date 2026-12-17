//
//  RatingBadgeView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class RatingBadgeView: UIView {
    private let stackView = UIStackView()
    private let starView = UIImageView()
    private let valueLabel = UILabel()

    init(value: Double) {
        super.init(frame: .zero)
        setupView()
        configure(value: value)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .app.surface
        layer.borderWidth = AppMetrics.border
        layer.borderColor = UIColor.app.border.cgColor
        layer.masksToBounds = true

        starView.image = UIImage(
            systemName: "star.fill",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 9, weight: .bold)
        )
        starView.tintColor = .app.primary
        starView.contentMode = .center

        valueLabel.font = .app.badge
        valueLabel.textColor = .app.textPrimary

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 4, left: 7, bottom: 4, right: 7)
        stackView.addArrangedSubview(starView)
        stackView.addArrangedSubview(valueLabel)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        isAccessibilityElement = true
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }

    func configure(value: Double) {
        valueLabel.text = TextFormatting.rating(value)
        accessibilityLabel = "Rating \(TextFormatting.rating(value))"
    }
}

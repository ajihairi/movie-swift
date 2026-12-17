//
//  InfoChipView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class InfoChipView: UIView {
    private let label = UILabel()

    init(text: String, accent: UIColor = .app.textSecondary) {
        super.init(frame: .zero)
        setupView(text: text, accent: accent)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func setupView(text: String, accent: UIColor) {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .app.surface
        layer.borderWidth = AppMetrics.border
        layer.borderColor = UIColor.app.border.cgColor
        layer.masksToBounds = true

        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .app.label
        label.textColor = accent
        label.text = text
        label.numberOfLines = 1
        addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -5)
        ])
    }

    func configure(text: String, accent: UIColor = .app.textSecondary) {
        label.text = text
        label.textColor = accent
        isHidden = text.isEmpty
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }
}

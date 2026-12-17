//
//  FooterLoadingView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class FooterLoadingView: UIView {
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let label = UILabel()
    private let stackView = UIStackView()

    init(label text: String = "Loading...") {
        super.init(frame: .zero)
        setupView(text: text)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func setupView(text: String) {
        translatesAutoresizingMaskIntoConstraints = false

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.color = .app.textSecondary
        spinner.startAnimating()

        label.font = .app.label
        label.textColor = .app.textSecondary
        label.text = text.uppercased()
        label.textAlignment = .center

        let attributed = NSAttributedString(
            string: text.uppercased(),
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.app.textSecondary,
                .kern: 1.2
            ]
        )
        label.attributedText = attributed

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = AppMetrics.sm
        stackView.addArrangedSubview(spinner)
        stackView.addArrangedSubview(label)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: AppMetrics.lg),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -AppMetrics.lg)
        ])
    }
}

//
//  SectionHeaderView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class SectionHeaderView: UIView {
    private let accentBar = UIView()
    private let titleLabel = UILabel()
    private let trailingLabel = UILabel()
    private let stackView = UIStackView()

    init(title: String, trailing: String? = nil, accent: UIColor = .app.primary) {
        super.init(frame: .zero)
        setupView(title: title, trailing: trailing, accent: accent)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(title: "", trailing: nil, accent: .app.primary)
    }

    private func setupView(title: String, trailing: String?, accent: UIColor) {
        translatesAutoresizingMaskIntoConstraints = false

        accentBar.translatesAutoresizingMaskIntoConstraints = false
        accentBar.backgroundColor = accent
        accentBar.layer.cornerRadius = 1.5

        titleLabel.font = .app.section
        titleLabel.textColor = .app.textPrimary
        titleLabel.text = title
        titleLabel.numberOfLines = 0

        trailingLabel.font = .app.label
        trailingLabel.textColor = .app.textSecondary
        trailingLabel.text = trailing?.uppercased()
        trailingLabel.isHidden = trailing == nil

        let titleStack = UIStackView(arrangedSubviews: [accentBar, titleLabel])
        titleStack.axis = .horizontal
        titleStack.alignment = .center
        titleStack.spacing = 8

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = AppMetrics.sm
        stackView.addArrangedSubview(titleStack)
        stackView.addArrangedSubview(UIView())
        stackView.addArrangedSubview(trailingLabel)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            accentBar.widthAnchor.constraint(equalToConstant: 3),
            accentBar.heightAnchor.constraint(equalToConstant: 14),
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func configure(title: String, trailing: String? = nil) {
        titleLabel.text = title
        trailingLabel.text = trailing?.uppercased()
        trailingLabel.isHidden = trailing == nil
    }
}

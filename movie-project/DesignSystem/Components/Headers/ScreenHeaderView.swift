//
//  ScreenHeaderView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class ScreenHeaderView: UIView {
    var isTranslucent = false {
        didSet {
            backgroundColor = isTranslucent
                ? UIColor.app.background.withAlphaComponent(0.10)
                : .clear
        }
    }

    private let textStack = UIStackView()
    private let titleRow = UIStackView()
    private let titleLabel = UILabel()
    private let badgeLabel = InsetPillLabel()
    private let subtitleLabel = UILabel()

    init(title: String? = nil, badge: String? = nil, subtitle: String? = nil) {
        super.init(frame: .zero)
        setupView()
        configure(title: title, badge: badge, subtitle: subtitle)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false

        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.axis = .vertical
        textStack.alignment = .leading
        textStack.spacing = AppMetrics.sm

        titleRow.translatesAutoresizingMaskIntoConstraints = false
        titleRow.axis = .horizontal
        titleRow.alignment = .firstBaseline
        titleRow.spacing = AppMetrics.sm

        titleLabel.font = .app.display
        titleLabel.textColor = .app.textPrimary
        titleLabel.numberOfLines = 0

        badgeLabel.font = .app.label
        badgeLabel.textColor = .app.textPrimary
        badgeLabel.numberOfLines = 1
        badgeLabel.backgroundColor = .app.inactiveSurface
        badgeLabel.layer.borderWidth = AppMetrics.border
        badgeLabel.layer.borderColor = UIColor.app.border.cgColor
        badgeLabel.layer.masksToBounds = true

        subtitleLabel.font = .app.body
        subtitleLabel.textColor = .app.textSecondary
        subtitleLabel.numberOfLines = 0

        titleRow.addArrangedSubview(titleLabel)
        titleRow.addArrangedSubview(badgeLabel)
        textStack.addArrangedSubview(titleRow)
        textStack.addArrangedSubview(subtitleLabel)
        addSubview(textStack)

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: topAnchor),
            textStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            textStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            textStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func configure(title: String?, badge: String? = nil, subtitle: String? = nil) {
        let trimmedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasTitle = !(trimmedTitle ?? "").isEmpty
        let trimmedSubtitle = subtitle?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasSubtitle = !(trimmedSubtitle ?? "").isEmpty

        titleLabel.text = trimmedTitle
        titleLabel.isHidden = !hasTitle
        badgeLabel.isHidden = !hasTitle || badge == nil
        if let badge {
            badgeLabel.text = " \(badge) "
        }

        titleRow.isHidden = !hasTitle
        subtitleLabel.text = trimmedSubtitle
        subtitleLabel.isHidden = !hasSubtitle
        textStack.isHidden = !hasTitle && !hasSubtitle
    }
}

private final class InsetPillLabel: UILabel {
    private let inset = UIEdgeInsets(top: 2, left: 8, bottom: 2, right: 8)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: inset))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + inset.left + inset.right,
            height: size.height + inset.top + inset.bottom
        )
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }
}

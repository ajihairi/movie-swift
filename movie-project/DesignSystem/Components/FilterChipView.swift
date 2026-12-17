//
//  FilterChipView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class FilterChipView: UIControl {
    var onTap: (() -> Void)?

    var isChipSelected = false {
        didSet {
            updateAppearance()
        }
    }

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let stackView = UIStackView()

    init(
        title: String,
        systemImage: String? = nil,
        isSelected: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.onTap = onTap
        isChipSelected = isSelected
        super.init(frame: .zero)
        setupView(title: title, systemImage: systemImage)
        updateAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(title: "", systemImage: nil)
        updateAppearance()
    }

    private func setupView(title: String, systemImage: String?) {
        translatesAutoresizingMaskIntoConstraints = false
        layer.borderWidth = AppMetrics.border
        layer.borderColor = UIColor.app.primary.cgColor
        layer.masksToBounds = true

        iconView.tintColor = .app.textPrimary
        iconView.contentMode = .center
        if let systemImage {
            iconView.image = UIImage(
                systemName: systemImage,
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
            )
        } else {
            iconView.isHidden = true
        }
        iconView.setContentHuggingPriority(.required, for: .horizontal)

        titleLabel.attributedText = NSAttributedString(
            string: title.uppercased(),
            attributes: [
                .font: UIFont.app.label,
                .foregroundColor: UIColor.app.textPrimary,
                .kern: 1.2
            ]
        )
        titleLabel.numberOfLines = 1

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 6
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(
            top: AppMetrics.sm,
            left: AppMetrics.md,
            bottom: AppMetrics.sm,
            right: AppMetrics.md
        )
        stackView.isUserInteractionEnabled = false
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(titleLabel)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }

    override var isHighlighted: Bool {
        didSet {
            alpha = isHighlighted ? 0.5 : 1
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }

    @objc private func handleTap() {
        onTap?()
    }

    func updateAppearance() {
        backgroundColor = isChipSelected ? .app.primary : .app.surface
        accessibilityTraits = isChipSelected ? [.button, .selected] : .button
    }
}

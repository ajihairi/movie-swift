//
//  InfoBannerView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class InfoBannerView: UIView {
    private let iconView = UIImageView()
    private let messageLabel = UILabel()
    private let dismissButton = PressableButton(type: .system)
    private let stackView = UIStackView()

    private var onDismiss: (() -> Void)?

    init(
        message: String,
        accent: UIColor = .app.secondary,
        onDismiss: @escaping () -> Void
    ) {
        super.init(frame: .zero)
        self.onDismiss = onDismiss
        setupView()
        configure(message: message, accent: accent)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        appSurface(.app.surface, border: .app.border)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .top
        stackView.spacing = AppMetrics.sm

        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(
            systemName: "exclamationmark.circle",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        )
        iconView.contentMode = .center

        messageLabel.font = .app.meta
        messageLabel.textColor = .app.textSecondary
        messageLabel.numberOfLines = 0

        dismissButton.translatesAutoresizingMaskIntoConstraints = false
        dismissButton.setImage(
            UIImage(
                systemName: "xmark",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .bold)
            ),
            for: .normal
        )
        dismissButton.tintColor = .app.textSecondary
        dismissButton.backgroundColor = .app.inactiveSurface
        dismissButton.layer.cornerRadius = 12
        dismissButton.layer.borderWidth = AppMetrics.border
        dismissButton.layer.borderColor = UIColor.app.border.cgColor
        dismissButton.accessibilityLabel = "Dismiss"
        dismissButton.addAction(UIAction { [weak self] _ in self?.onDismiss?() }, for: .touchUpInside)

        let spacer = UIView()
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(messageLabel)
        stackView.addArrangedSubview(spacer)
        stackView.addArrangedSubview(dismissButton)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 16),
            iconView.heightAnchor.constraint(equalToConstant: 16),
            dismissButton.widthAnchor.constraint(equalToConstant: 24),
            dismissButton.heightAnchor.constraint(equalToConstant: 24),

            stackView.topAnchor.constraint(equalTo: topAnchor, constant: AppMetrics.md),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: AppMetrics.md),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -AppMetrics.md),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -AppMetrics.md)
        ])
    }

    func configure(message: String, accent: UIColor) {
        messageLabel.text = message
        iconView.tintColor = accent
    }
}

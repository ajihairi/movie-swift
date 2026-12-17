//
//  InlineRetryFooterView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class InlineRetryFooterView: UIView {
    private let iconView = UIImageView()
    private let messageLabel = UILabel()
    private let retryButton = PressableButton(type: .system)
    private let stackView = UIStackView()

    init(
        message: String,
        accent: UIColor = .app.secondary,
        onRetry: @escaping () -> Void
    ) {
        super.init(frame: .zero)
        setupView(message: message, accent: accent, onRetry: onRetry)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func setupView(message: String, accent: UIColor, onRetry: @escaping () -> Void) {
        translatesAutoresizingMaskIntoConstraints = false
        appSurface(.app.surface, border: .app.border)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = AppMetrics.md

        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(
            systemName: "arrow.clockwise",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        )
        iconView.tintColor = accent
        iconView.contentMode = .center

        messageLabel.font = .app.meta
        messageLabel.textColor = .app.textSecondary
        messageLabel.numberOfLines = 0
        messageLabel.text = message

        var configuration = UIButton.Configuration.plain()
        configuration.title = "Retry"
        configuration.baseForegroundColor = accent
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        configuration.background.cornerRadius = 14
        configuration.background.strokeColor = accent
        configuration.background.strokeWidth = AppMetrics.border
        configuration.background.backgroundColor = .app.surface
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
            incoming in
            var outgoing = incoming
            outgoing.font = .app.label
            return outgoing
        }
        retryButton.configuration = configuration
        retryButton.addAction(UIAction { _ in onRetry() }, for: .touchUpInside)
        retryButton.setContentHuggingPriority(.required, for: .horizontal)
        retryButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(messageLabel)
        stackView.addArrangedSubview(retryButton)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 16),
            iconView.heightAnchor.constraint(equalToConstant: 16),

            stackView.topAnchor.constraint(equalTo: topAnchor, constant: AppMetrics.md),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: AppMetrics.md),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -AppMetrics.md),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -AppMetrics.md)
        ])
    }
}

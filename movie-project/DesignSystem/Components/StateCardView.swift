//
//  StateCardView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class StateCardView: UIView {
    enum Kind {
        case error
        case empty

        var symbol: String {
            switch self {
            case .error: "exclamationmark.triangle"
            case .empty: "tray"
            }
        }

        var accent: UIColor {
            switch self {
            case .error: .app.secondary
            case .empty: .app.primary
            }
        }
    }

    private let stackView = UIStackView()
    private let iconContainer = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let retryButton = PressableButton(type: .system)

    init(
        kind: Kind,
        title: String,
        message: String,
        retryTitle: String = "Coba lagi",
        onRetry: (() -> Void)? = nil
    ) {
        super.init(frame: .zero)
        setupView(
            kind: kind,
            title: title,
            message: message,
            retryTitle: retryTitle,
            onRetry: onRetry
        )
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func setupView(
        kind: Kind,
        title: String,
        message: String,
        retryTitle: String,
        onRetry: (() -> Void)?
    ) {
        translatesAutoresizingMaskIntoConstraints = false
        appSurface(.app.surface)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .leading
        stackView.spacing = AppMetrics.md

        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.backgroundColor = .app.inactiveSurface
        iconContainer.layer.cornerRadius = AppMetrics.radiusSmall
        iconContainer.layer.cornerCurve = .continuous

        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(
            systemName: kind.symbol,
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        )
        iconView.tintColor = kind.accent
        iconView.contentMode = .center
        iconContainer.addSubview(iconView)

        titleLabel.font = .app.section
        titleLabel.textColor = .app.textPrimary
        titleLabel.text = title
        titleLabel.numberOfLines = 0

        messageLabel.font = .app.body
        messageLabel.textColor = .app.textSecondary
        messageLabel.text = message
        messageLabel.numberOfLines = 0

        stackView.addArrangedSubview(iconContainer)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(messageLabel)

        if let onRetry {
            retryButton.translatesAutoresizingMaskIntoConstraints = false
            var configuration = UIButton.Configuration.plain()
            configuration.title = retryTitle.uppercased()
            configuration.baseForegroundColor = kind.accent
            configuration.contentInsets = NSDirectionalEdgeInsets(
                top: AppMetrics.sm + 2,
                leading: AppMetrics.lg,
                bottom: AppMetrics.sm + 2,
                trailing: AppMetrics.lg
            )
            configuration.background.cornerRadius = AppMetrics.radiusLarge
            configuration.background.strokeColor = kind.accent
            configuration.background.strokeWidth = AppMetrics.border
            configuration.background.backgroundColor = .clear
            configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
                incoming in
                var outgoing = incoming
                outgoing.font = .app.label
                return outgoing
            }
            retryButton.configuration = configuration
            retryButton.addAction(UIAction { _ in onRetry() }, for: .touchUpInside)
            retryButton.widthAnchor.constraint(equalTo: stackView.widthAnchor).isActive = true
            stackView.addArrangedSubview(retryButton)
        }

        addSubview(stackView)

        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),

            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),

            stackView.topAnchor.constraint(equalTo: topAnchor, constant: AppMetrics.lg),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: AppMetrics.lg),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -AppMetrics.lg),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -AppMetrics.lg)
        ])
    }
}

//
//  PrimaryButtonContainerView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class PrimaryButtonContainerView: UIView {
    private let button = PressableButton(type: .system)
    private var action: (() -> Void)?

    init(title: String = "Apply", action: @escaping () -> Void) {
        self.action = action
        super.init(frame: .zero)
        setupView(title: title)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(title: "Apply")
    }

    private func setupView(title: String) {
        translatesAutoresizingMaskIntoConstraints = false

        button.translatesAutoresizingMaskIntoConstraints = false
        button.addAction(UIAction { [weak self] _ in self?.action?() }, for: .touchUpInside)
        addSubview(button)

        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            button.leadingAnchor.constraint(equalTo: leadingAnchor, constant: AppMetrics.lg),
            button.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -AppMetrics.lg),
            button.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -42)
        ])

        setTitle(title)
    }

    func setTitle(_ title: String) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = .app.primary
        configuration.baseForegroundColor = .white
        configuration.contentInsets = NSDirectionalEdgeInsets(
            top: 14,
            leading: AppMetrics.lg,
            bottom: 14,
            trailing: AppMetrics.lg
        )
        configuration.background.cornerRadius = 12
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
            incoming in
            var outgoing = incoming
            outgoing.font = .app.button
            return outgoing
        }
        button.configuration = configuration
    }
}

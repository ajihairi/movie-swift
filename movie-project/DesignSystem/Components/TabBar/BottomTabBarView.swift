//
//  BottomTabBarView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class BottomTabBarView: UIView {
    var onSelectTab: ((AppTab) -> Void)?

    var selectedTab: AppTab = .genres {
        didSet {
            updateSelection()
        }
    }

    private let stackView = UIStackView()
    private let topBorder = UIView()
    private var items: [AppTab: TabBarItemControl] = [:]

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .app.surface

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.spacing = 0

        topBorder.translatesAutoresizingMaskIntoConstraints = false
        topBorder.backgroundColor = .app.border

        addSubview(stackView)
        addSubview(topBorder)

        NSLayoutConstraint.activate([
            topBorder.topAnchor.constraint(equalTo: topAnchor),
            topBorder.leadingAnchor.constraint(equalTo: leadingAnchor),
            topBorder.trailingAnchor.constraint(equalTo: trailingAnchor),
            topBorder.heightAnchor.constraint(equalToConstant: 1),

            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.heightAnchor.constraint(equalToConstant: 56)
        ])

        for tab in AppTab.allCases {
            let item = TabBarItemControl(tab: tab)
            item.addTarget(self, action: #selector(didTapItem(_:)), for: .touchUpInside)
            stackView.addArrangedSubview(item)
            items[tab] = item
        }

        updateSelection()
    }

    @objc private func didTapItem(_ sender: TabBarItemControl) {
        onSelectTab?(sender.tab)
    }

    private func updateSelection() {
        for (tab, item) in items {
            item.apply(isSelected: tab == selectedTab)
        }
    }
}

private final class TabBarItemControl: UIControl {
    let tab: AppTab

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let indicatorView = UIView()

    init(tab: AppTab) {
        self.tab = tab
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isHighlighted: Bool {
        didSet {
            alpha = isHighlighted ? 0.5 : 1
        }
    }

    private func setupView() {
        isAccessibilityElement = true
        accessibilityLabel = tab.title
        accessibilityTraits = .button

        indicatorView.translatesAutoresizingMaskIntoConstraints = false
        indicatorView.layer.cornerRadius = 1.5
        indicatorView.backgroundColor = .clear

        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit
        iconView.tintColor = .app.disabledBackground

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .app.label
        titleLabel.text = tab.title
        titleLabel.textAlignment = .center
        titleLabel.textColor = .app.disabledBackground

        addSubview(indicatorView)
        addSubview(iconView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            indicatorView.topAnchor.constraint(equalTo: topAnchor),
            indicatorView.centerXAnchor.constraint(equalTo: centerXAnchor),
            indicatorView.widthAnchor.constraint(equalToConstant: 24),
            indicatorView.heightAnchor.constraint(equalToConstant: 3),

            iconView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconView.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 4),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -4),
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -6)
        ])
    }

    func apply(isSelected: Bool) {
        let color: UIColor = isSelected
            ? .app.primary
            : .app.disabledBackground

        let configuration = UIImage.SymbolConfiguration(
            pointSize: isSelected ? 20 : 17,
            weight: isSelected ? .bold : .regular
        )
        iconView.image = UIImage(systemName: tab.systemImage, withConfiguration: configuration)
        iconView.tintColor = color
        titleLabel.textColor = color
        indicatorView.backgroundColor = isSelected
            ? .app.primary
            : .clear
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
}

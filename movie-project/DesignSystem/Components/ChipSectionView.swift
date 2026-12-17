//
//  ChipSectionView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class ChipSectionView: UIView {
    private let scrollView = UIScrollView()
    private let chipStackView = UIStackView()
    private let resetButton = PressableButton(type: .system)
    private let rowStackView = UIStackView()
    private var onReset: (() -> Void)?

    init(chips: [FilterChipView], onReset: (() -> Void)? = nil) {
        self.onReset = onReset
        super.init(frame: .zero)
        setupView(chips: chips)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(chips: [])
    }

    private func setupView(chips: [FilterChipView]) {
        translatesAutoresizingMaskIntoConstraints = false

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false

        chipStackView.translatesAutoresizingMaskIntoConstraints = false
        chipStackView.axis = .horizontal
        chipStackView.alignment = .center
        chipStackView.spacing = AppMetrics.sm
        scrollView.addSubview(chipStackView)

        resetButton.translatesAutoresizingMaskIntoConstraints = false
        resetButton.setTitle("Reset", for: .normal)
        resetButton.titleLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        resetButton.setTitleColor(.app.alert, for: .normal)
        resetButton.setContentHuggingPriority(.required, for: .horizontal)
        resetButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        resetButton.isHidden = onReset == nil
        resetButton.addAction(UIAction { [weak self] _ in self?.onReset?() }, for: .touchUpInside)

        rowStackView.translatesAutoresizingMaskIntoConstraints = false
        rowStackView.axis = .horizontal
        rowStackView.alignment = .center
        rowStackView.spacing = AppMetrics.sm
        rowStackView.addArrangedSubview(scrollView)
        rowStackView.addArrangedSubview(resetButton)
        addSubview(rowStackView)

        NSLayoutConstraint.activate([
            chipStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            chipStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            chipStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            chipStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            scrollView.heightAnchor.constraint(equalTo: chipStackView.heightAnchor),

            rowStackView.topAnchor.constraint(equalTo: topAnchor),
            rowStackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            rowStackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            rowStackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        setChips(chips)
    }

    func setChips(_ chips: [FilterChipView]) {
        chipStackView.arrangedSubviews.forEach {
            chipStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        chips.forEach { chipStackView.addArrangedSubview($0) }
        setNeedsLayout()
    }

    func configure(chips: [FilterChipView], onReset: (() -> Void)?) {
        self.onReset = onReset
        resetButton.isHidden = onReset == nil
        setChips(chips)
    }
}

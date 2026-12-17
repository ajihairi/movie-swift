//
//  SearchFieldView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class SearchFieldView: UIView, UITextFieldDelegate {
    var onTextChange: ((String) -> Void)?
    var onSubmit: ((String) -> Void)?

    let textField = UITextField()
    private let iconView = UIImageView()
    private let clearButton = PressableButton(type: .system)
    private let stackView = UIStackView()

    var text: String {
        get { textField.text ?? "" }
        set {
            textField.text = newValue
            updateClearButton()
        }
    }

    init(placeholder: String = "Search", onSubmit: ((String) -> Void)? = nil) {
        self.onSubmit = onSubmit
        super.init(frame: .zero)
        setupView(placeholder: placeholder)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView(placeholder: "Search")
    }

    private func setupView(placeholder: String) {
        translatesAutoresizingMaskIntoConstraints = false
        appSurface(.app.surface)

        iconView.image = UIImage(
            systemName: "magnifyingglass",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
        )
        iconView.tintColor = .app.textSecondary
        iconView.contentMode = .center
        iconView.setContentHuggingPriority(.required, for: .horizontal)

        textField.font = .app.body
        textField.textColor = .app.textPrimary
        textField.tintColor = .app.primary
        textField.borderStyle = .none
        textField.returnKeyType = .search
        textField.clearButtonMode = .never
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor.app.textSecondary]
        )
        textField.delegate = self
        textField.addTarget(self, action: #selector(editingChanged), for: .editingChanged)

        clearButton.setImage(
            UIImage(
                systemName: "xmark.circle.fill",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
            ),
            for: .normal
        )
        clearButton.tintColor = .app.textSecondary
        clearButton.accessibilityLabel = "Clear"
        clearButton.widthAnchor.constraint(equalToConstant: 24).isActive = true
        clearButton.heightAnchor.constraint(equalToConstant: 24).isActive = true
        clearButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.textField.text = ""
            self.updateClearButton()
            self.onTextChange?("")
        }, for: .touchUpInside)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = AppMetrics.sm
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 10, left: AppMetrics.md, bottom: 10, right: AppMetrics.md)
        stackView.addArrangedSubview(iconView)
        stackView.addArrangedSubview(textField)
        stackView.addArrangedSubview(clearButton)
        addSubview(stackView)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 16),
            iconView.heightAnchor.constraint(equalToConstant: 16),

            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        updateClearButton()
    }

    @objc private func editingChanged() {
        updateClearButton()
        onTextChange?(text)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        onSubmit?(text)
        textField.resignFirstResponder()
        return true
    }

    private func updateClearButton() {
        clearButton.isHidden = text.isEmpty
    }
}

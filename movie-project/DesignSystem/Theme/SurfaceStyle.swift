//
//  SurfaceStyle.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

extension UIView {
    func appBackground() {
        backgroundColor = .app.background
    }

    /// Styling surface: solid fill, hairline border
    @discardableResult
    func appSurface(
        _ fill: UIColor = .app.surface,
        radius: CGFloat = AppMetrics.radiusCard,
        border: UIColor? = .app.border
    ) -> Self {
        backgroundColor = fill
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        layer.masksToBounds = true

        if let border {
            layer.borderWidth = AppMetrics.border
            layer.borderColor = border.cgColor
        } else {
            layer.borderWidth = 0
            layer.borderColor = UIColor.clear.cgColor
        }

        return self
    }

    @discardableResult
    func appPill(
        _ fill: UIColor = .app.inactiveSurface,
        border: UIColor? = .app.border,
        radius: CGFloat = AppMetrics.radiusLarge
    ) -> Self {
        backgroundColor = fill
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        layer.masksToBounds = true

        if let border {
            layer.borderWidth = AppMetrics.border
            layer.borderColor = border.cgColor
        } else {
            layer.borderWidth = 0
            layer.borderColor = UIColor.clear.cgColor
        }

        return self
    }
}

final class PressableButton: UIButton {
    override var isHighlighted: Bool {
        didSet {
            alpha = isHighlighted ? 0.5 : 1
        }
    }
}

extension UIButton {
    func applyOutlineStyle(accent: UIColor = .app.primary) {
        setTitleColor(accent, for: .normal)
        titleLabel?.font = .app.label
        titleLabel?.textAlignment = .center
        backgroundColor = .clear
        layer.borderWidth = AppMetrics.border
        layer.borderColor = accent.cgColor
        layer.cornerRadius = AppMetrics.radiusLarge
        layer.cornerCurve = .continuous
        clipsToBounds = true
    }
}

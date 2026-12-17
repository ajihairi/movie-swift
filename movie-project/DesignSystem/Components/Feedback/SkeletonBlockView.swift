//
//  SkeletonBlockView.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class SkeletonBlockView: UIView {
    init(height: CGFloat = 180) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .app.inactiveSurface
        layer.cornerRadius = AppMetrics.radiusCard
        layer.cornerCurve = .continuous
        heightAnchor.constraint(equalToConstant: height).isActive = true
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .app.inactiveSurface
        layer.cornerRadius = AppMetrics.radiusCard
        layer.cornerCurve = .continuous
    }
}

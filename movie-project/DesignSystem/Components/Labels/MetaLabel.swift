//
//  MetaLabel.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class MetaLabel: UILabel {
    init(text: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        font = .app.meta
        textColor = .app.textSecondary
        numberOfLines = 1
        lineBreakMode = .byTruncatingTail
        self.text = text
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        translatesAutoresizingMaskIntoConstraints = false
        font = .app.meta
        textColor = .app.textSecondary
        numberOfLines = 1
        lineBreakMode = .byTruncatingTail
    }
}

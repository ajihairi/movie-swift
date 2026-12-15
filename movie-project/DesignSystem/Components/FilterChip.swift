//
//  FilterChip.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct FilterChip: View {
    let title: String
    var systemImage: String?
    var isSelected = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 12, weight: .semibold))
                }

                Text(title)
                    .font(.app.label)
                    .textCase(.uppercase)
                    .tracking(1.2)
            }
            .foregroundStyle(isSelected ? Color.app.textPrimary : Color.app.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .appPill(
                isSelected ? Color.app.primary : Color.app.inactiveSurface,
                border: Color.app.border
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

//
//  ChipSection.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct ChipSection: View {
    let chips: [FilterChip]
    var resetAction: (() -> Void)?

    var body: some View {
        HStack(alignment: .center, spacing: AppMetrics.sm) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppMetrics.sm) {
                    ForEach(chips.indices, id: \.self) { index in
                        chips[index]
                    }
                }
            }

            if let resetAction {
                Button("Reset", action: resetAction)
                    .font(.app.label)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.app.alert)
                    .padding(.vertical, 8)
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("Reset filters")
            }
        }
    }
}

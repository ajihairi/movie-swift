//
//  BottomTabBar.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct BottomTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(
                                .system(
                                    size: selection == tab ? 20 : 17,
                                    weight: selection == tab ? .bold : .regular
                                )
                            )
                            .frame(height: 24)

                        Text(tab.title)
                            .font(.app.label)
                    }
                    .foregroundStyle(selection == tab ? Color.app.primary : Color.app.disabledBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    .overlay(alignment: .top) {
                        Capsule()
                            .fill(selection == tab ? Color.app.primary : Color.clear)
                            .frame(width: 24, height: 3)
                    }
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selection == tab ? .isSelected : [])
            }
        }
        .background(
            Color.app.surface
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.app.border)
                .frame(height: 1)
        }
    }
}

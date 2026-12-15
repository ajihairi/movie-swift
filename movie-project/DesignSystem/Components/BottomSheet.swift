//
//  BottomSheet.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

struct BottomSheet<Content: View>: View {
    let title: String
    let applyTitle: String
    let onApply: () -> Void
    let onDismiss: () -> Void
    let content: Content

    init(
        title: String,
        applyTitle: String = "Apply",
        onApply: @escaping () -> Void,
        onDismiss: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.applyTitle = applyTitle
        self.onApply = onApply
        self.onDismiss = onDismiss
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.18)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    header

                    ScrollView {
                        VStack(spacing: 0) {
                            content
                        }
                        .padding(.horizontal, 16)
                    }
                    .scrollIndicators(.hidden)

                    PrimaryButtonContainer(title: applyTitle, action: onApply)
                }
                .padding(0)
                .frame(width: proxy.size.width, height: proxy.size.height / 2, alignment: .top)
                .background(.ultraThinMaterial)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 16,
                        topTrailingRadius: 16,
                        style: .continuous
                    )
                )
                .contentShape(Rectangle())
                .zIndex(1)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Capsule()
                    .fill(Color.app.textSecondary)
                    .frame(width: 150, height: 2)

                HStack {
                    Spacer()

                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.app.textPrimary)
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(PressableButtonStyle())
                    .accessibilityLabel("Close")
                }
            }

            Text(title)
                .font(.app.cardTitle)
                .foregroundStyle(Color.app.textPrimary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }
}

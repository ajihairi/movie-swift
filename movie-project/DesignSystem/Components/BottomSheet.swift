//
//  BottomSheet.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

private struct BottomSheetBackdropMask: Shape {
    let sheetHeight: CGFloat
    let cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let sheetTop = rect.maxY - sheetHeight
        let radius = cornerRadius

        path.addRect(rect)

        var cutout = Path()
        cutout.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        cutout.addLine(to: CGPoint(x: rect.minX, y: sheetTop + radius))
        cutout.addQuadCurve(
            to: CGPoint(x: rect.minX + radius, y: sheetTop),
            control: CGPoint(x: rect.minX, y: sheetTop)
        )
        cutout.addLine(to: CGPoint(x: rect.maxX - radius, y: sheetTop))
        cutout.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: sheetTop + radius),
            control: CGPoint(x: rect.maxX, y: sheetTop)
        )
        cutout.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        cutout.closeSubpath()

        path.addPath(cutout)
        return path
    }
}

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
            let sheetHeight = proxy.size.height / 2

            ZStack(alignment: .bottom) {
                // masking buat blurr bg bottomsheet
                Color.black.opacity(0.18)
                    .mask(
                        BottomSheetBackdropMask(
                            sheetHeight: sheetHeight,
                            cornerRadius: 16
                        )
                        .fill(Color.white, style: FillStyle(eoFill: true))
                        .ignoresSafeArea()
                    )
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
                .frame(width: proxy.size.width, height: sheetHeight, alignment: .top)
                .background(.ultraThinMaterial)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 16,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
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

//
//  RefreshableScreen.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

private nonisolated struct ScrollOffsetPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct ScrollOffsetObserver: ViewModifier {
    @Binding var isScrolled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y > 1
            } action: { _, newValue in
                if isScrolled != newValue {
                    isScrolled = newValue
                }
            }
        } else {
            content.onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                let newValue = offset < -1
                if isScrolled != newValue {
                    isScrolled = newValue
                }
            }
        }
    }
}

struct RefreshableScreen<Header: View, Content: View>: View {
    let onRefresh: () async -> Void
    let header: Header
    let content: Content
    let contentHorizontalPadding: CGFloat
    let isTranslucent: Bool

    @State private var isHeaderElevated = false

    init(
        isTranslucent: Bool = false,
        contentHorizontalPadding: CGFloat = AppMetrics.xl,
        onRefresh: @escaping () async -> Void,
        @ViewBuilder header: () -> Header,
        @ViewBuilder content: () -> Content
    ) {
        self.isTranslucent = isTranslucent
        self.contentHorizontalPadding = contentHorizontalPadding
        self.onRefresh = onRefresh
        self.header = header()
        self.content = content()
    }

    var body: some View {
        Group {
            if isTranslucent {
                ZStack(alignment: .top) {
                    scrollContent
                    headerView
                }
            } else {
                VStack(spacing: 0) {
                    headerView
                    scrollContent
                }
            }
        }
        .appBackground()
    }

    private var headerView: some View {
        header
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color.app.background.opacity(
                    isTranslucent ? (isHeaderElevated ? 0.80 : 0.10) : 1
                )
            )
            .overlay(alignment: .bottom) {
                if !isTranslucent {
                    Rectangle()
                        .fill(Color.app.border.opacity(isHeaderElevated ? 1 : 0))
                        .frame(height: 1)
                }
            }
            .shadow(
                color: Color.black.opacity(isHeaderElevated ? 0.10 : 0),
                radius: 4,
                x: 0,
                y: 2
            )
            .animation(.easeOut(duration: 0.18), value: isHeaderElevated)
            .zIndex(1)
    }

    private var scrollContent: some View {
        ScrollView {
            GeometryReader { proxy in
                Color.clear.preference(
                    key: ScrollOffsetPreferenceKey.self,
                    value: proxy.frame(in: .named("refreshableScreenScroll")).minY
                )
            }
            .frame(height: 0)

            VStack(alignment: .leading, spacing: AppMetrics.xxl) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, contentHorizontalPadding)
            .padding(.top, isTranslucent ? 0 : AppMetrics.md)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled(isTranslucent)
        .coordinateSpace(name: "refreshableScreenScroll")
        .modifier(ScrollOffsetObserver(isScrolled: $isHeaderElevated))
        .refreshable { await onRefresh() }
    }
}

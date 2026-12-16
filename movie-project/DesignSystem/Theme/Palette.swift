//
//  Palette.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

extension Color {
    // Buat ngeconvert hex string ke RGB biar usage lgsg paste hex nya tanpa 0x
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255

        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }

    // tema flat UI
    enum app {
        static let background = Color(hex: "FFFFFF") // ⬜️ White
        static let surface = Color(hex: "FFFFFF") // ⬜️ White
        static let primary = Color(hex: "B3C739") // 🟩 Lime Green
        static let secondary = Color(hex: "0963DB") // 🟦 Bright Blue
        static let textPrimary = Color(hex: "001E42") // 🟦 Dark Navy
        static let textSecondary = Color(hex: "4061AB") // 🟦 Steel Blue
        static let inactiveSurface = Color(hex: "DCDCDC") // ⬜️ Light Gray
        static let border = Color(hex: "DCDCDC") // ⬜️ Light Gray
        static let disabledBackground = Color(hex: "646464") // ⬛️ Charcoal Gray
        static let alert = Color(hex: "D32F2F") // 🟥 Alert Red
        static let reviewBackground = Color(hex: "FBFEFF") // 🧊 Ice White
    }
}

#Preview("App Color Palette") {
    let colors: [(String, String, Color)] = [
        ("background", "#FFFFFF", .app.background),
        ("surface", "#FFFFFF", .app.surface),
        ("primary", "#B3C739", .app.primary),
        ("secondary", "#0963DB", .app.secondary),
        ("textPrimary", "#001E42", .app.textPrimary),
        ("textSecondary", "#4061AB", .app.textSecondary),
        ("inactiveSurface", "#DCDCDC", .app.inactiveSurface),
        ("border", "#DCDCDC", .app.border),
        ("disabledBackground", "#646464", .app.disabledBackground),
        ("alert", "#D32F2F", .app.alert)
    ]

    ScrollView {
        VStack(spacing: 12) {
            ForEach(colors, id: \.0) { name, hex, color in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                    VStack(alignment: .leading) {
                        Text(name)
                            .font(.headline)
                        Text(hex)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
        }
        .padding()
    }
}

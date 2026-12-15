//
//  Palette.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import SwiftUI

extension Color {
    // Buat ngeconvert hex ke RGB biar usage lgsg di code paste hex nya.
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }

    // tema flat UI 
    enum app {
        static let background = Color(hex: 0xFFFFFF)
        static let surface = Color(hex: 0xFFFFFF)
        static let primary = Color(hex: 0xB3C739)
        static let secondary = Color(hex: 0x0963DB)
        static let textPrimary = Color(hex: 0x001E42)
        static let textSecondary = Color(hex: 0x4061AB)
        static let inactiveSurface = Color(hex: 0xDCDCDC)
        static let border = Color(hex: 0xDCDCDC)
        static let disabledBackground = Color(hex: 0x646464)
        static let alert = Color(hex: 0xD32F2F)
    }
}

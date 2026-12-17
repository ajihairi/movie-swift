//
//  Palette.swift
//  movie-project
//
//  Created by Hamzhya on 15/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

extension UIColor {
    // Buat ngeconvert hex string ke RGB biar usage lgsg paste hex nya tanpa 0x
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r = CGFloat((int >> 16) & 0xFF) / 255
        let g = CGFloat((int >> 8) & 0xFF) / 255
        let b = CGFloat(int & 0xFF) / 255

        self.init(red: r, green: g, blue: b, alpha: 1)
    }

    // tema flat UI
    enum app {
        static let background = UIColor(hex: "FFFFFF") // ⬜️ White
        static let surface = UIColor(hex: "FFFFFF") // ⬜️ White
        static let primary = UIColor(hex: "B3C739") // 🟩 Lime Green
        static let secondary = UIColor(hex: "0963DB") // 🟦 Bright Blue
        static let textPrimary = UIColor(hex: "001E42") // 🟦 Dark Navy
        static let textSecondary = UIColor(hex: "4061AB") // 🟦 Steel Blue
        static let inactiveSurface = UIColor(hex: "DCDCDC") // ⬜️ Light Gray
        static let border = UIColor(hex: "DCDCDC") // ⬜️ Light Gray
        static let disabledBackground = UIColor(hex: "646464") // ⬛️ Charcoal Gray
        static let alert = UIColor(hex: "D32F2F") // 🟥 Alert Red
        static let reviewBackground = UIColor(hex: "FBFEFF") // 🧊 Ice White
    }
}

//
//  Theme.swift
//  VedadTeamApp
//
//  Design System: Colors, Typography, Spacing, Radius
//  Uses system rounded design for Telegram-like feel
//

import SwiftUI
import UIKit

// MARK: - Colors

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }

    /// Hex string (e.g. "#0088CC") for persisting a chosen color in UserDefaults / backend settings.
    func toHexString() -> String {
        let uiColor = UIColor(self)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return "#000000"
        }
        return String(format: "#%02X%02X%02X", Int(red * 255), Int(green * 255), Int(blue * 255))
    }

    // Brand
    static let brandPrimary        = Color(hex: "0088cc")
    static let brandPrimaryDark    = Color(hex: "0077b6")
    static let brandAccent         = Color(hex: "2ca6e0")

    // Surfaces
    static let surface             = Color(.systemBackground).opacity(0.80)
    static let elevatedSurface     = Color(.systemBackground)
    static let secondaryBackground = Color(.systemGray6)
    static let separator           = Color(.systemGray4)

    // Feedback
    static let success             = Color(hex: "22c55e")
    static let warning             = Color(hex: "f59e0b")
    static let error               = Color(hex: "ef4444")
    static let info                = Color(hex: "0088cc")

    // Premium
    static let premiumGold         = Color(hex: "f59e0b")

    // Ranks
    static let rankRed             = Color(hex: "ef4444")
    static let rankGreen           = Color(hex: "22c55e")
    static let rankBlue            = Color(hex: "3b82f6")
}

// MARK: - Typography

extension Font {
    enum Vedad {
        static let largeTitle  = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1      = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2      = Font.system(size: 22, weight: .bold, design: .rounded)
        static let title3      = Font.system(size: 20, weight: .semibold, design: .rounded)
        static let headline    = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body        = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout     = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote    = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption1    = Font.system(size: 12, weight: .regular, design: .rounded)
        static let caption2    = Font.system(size: 11, weight: .regular, design: .rounded)
    }
}

// MARK: - Spacing

enum VedadSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

// MARK: - Corner Radius

enum VedadRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let circle: CGFloat = .greatestFiniteMagnitude
}

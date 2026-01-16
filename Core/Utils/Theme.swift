//
//  Theme.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

// MARK: - App Colors
struct AppColors {
    // 主色调
    static let primary = Color(hex: "FF9F43")
    static let secondary = Color(hex: "74B9FF")

    // 背景色
    static let background = Color(hex: "FEFEFE")
    static let backgroundDark = Color(hex: "1A1A2E")
    static let cardBackground = Color(hex: "FFFFFF")
    static let cardBackgroundDark = Color(hex: "2D2D44")

    // 文字色
    static let textPrimary = Color(hex: "2D3436")
    static let textSecondary = Color(hex: "636E72")
    static let textLight = Color(hex: "A0A0A0")

    // 分割线
    static let divider = Color(hex: "E8E8E8")

    // 心情颜色
    static let moodHappy = Color(hex: "FFD93D")      // 开心
    static let moodCalm = Color(hex: "6BCB77")       // 平静
    static let moodNeutral = Color(hex: "B8B8B8")    // 一般
    static let moodLow = Color(hex: "9B89B3")        // 低落
    static let moodSad = Color(hex: "5C7AEA")        // 难过

    static func moodColor(for mood: Int) -> Color {
        switch mood {
        case 5: return moodHappy
        case 4: return moodCalm
        case 3: return moodNeutral
        case 2: return moodLow
        case 1: return moodSad
        default: return moodNeutral
        }
    }
}

// MARK: - App Fonts
struct AppFonts {
    static func largeTitle() -> Font {
        .system(size: 28, weight: .bold)
    }

    static func title() -> Font {
        .system(size: 20, weight: .semibold)
    }

    static func body() -> Font {
        .system(size: 16, weight: .regular)
    }

    static func caption() -> Font {
        .system(size: 14, weight: .regular)
    }

    static func small() -> Font {
        .system(size: 12, weight: .regular)
    }
}

// MARK: - App Spacing
struct AppSpacing {
    static let pageMargin: CGFloat = 20
    static let cardSpacing: CGFloat = 16
    static let elementSpacing: CGFloat = 12
    static let compactSpacing: CGFloat = 8
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

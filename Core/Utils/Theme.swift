//
//  Theme.swift
//  MoodApp
//
//  Updated - 温暖治愈风设计系统 · 呼吸感 + 粒度感
//

import SwiftUI

// MARK: - App Colors
struct AppColors {
    // 主色调 - 温暖珊瑚橙
    static let primary = Color(hex: "FF8C6B")
    static let primaryLight = Color(hex: "FFB89A")
    static let primaryDark = Color(hex: "E07850")

    // 强调色
    static let accentPurple = Color(hex: "A78BFA")
    static let accentWarmYellow = Color(hex: "FDE68A")
    static let accentBlueGray = Color(hex: "94A3B8")

    // 背景系统
    static let background = Color(hex: "FAF7F5")
    static let backgroundDark = Color(hex: "1A1A24")
    static let cardBackground = Color(hex: "FFFFFF")
    static let cardBackgroundDark = Color(hex: "2A2A38")
    static let secondaryBackground = Color(hex: "F5F0ED")

    // 文字系统
    static let textPrimary = Color(hex: "2D2420")
    static let textSecondary = Color(hex: "8B7E78")
    static let textLight = Color(hex: "BFB5AE")

    // 分割线
    static let divider = Color(hex: "EDE8E5")

    // 情绪色 - 柔和版
    static let moodHappy = Color(hex: "FFD93D")
    static let moodHappyDeep = Color(hex: "FFB347")
    static let moodCalm = Color(hex: "A8E6CF")
    static let moodCalmDeep = Color(hex: "6BCB77")
    static let moodNeutral = Color(hex: "D4C5A9")
    static let moodNeutralDeep = Color(hex: "B8B8B8")
    static let moodLow = Color(hex: "C3B1E1")
    static let moodLowDeep = Color(hex: "9B89B3")
    static let moodSad = Color(hex: "89B5F7")
    static let moodSadDeep = Color(hex: "5C7AEA")

    static func moodColor(for score: Int) -> Color {
        switch score {
        case 5: return moodHappy
        case 4: return moodCalm
        case 3: return moodNeutral
        case 2: return moodLow
        case 1: return moodSad
        default: return moodNeutral
        }
    }

    static func moodGradient(for score: Int) -> [Color] {
        switch score {
        case 5: return [moodHappy, moodHappyDeep]
        case 4: return [moodCalm, moodCalmDeep]
        case 3: return [moodNeutral, moodNeutralDeep]
        case 2: return [moodLow, moodLowDeep]
        case 1: return [moodSad, moodSadDeep]
        default: return [moodNeutral, moodNeutralDeep]
        }
    }
}

// MARK: - App Fonts
struct AppFonts {
    // 标题层级 — 呼吸感
    static func largeTitle() -> Font { .system(size: 30, weight: .bold, design: .rounded) }
    static func title() -> Font { .system(size: 22, weight: .semibold, design: .rounded) }
    static func headline() -> Font { .system(size: 18, weight: .semibold, design: .rounded) }
    static func subtitle() -> Font { .system(size: 16, weight: .medium, design: .rounded) }

    // 正文层级
    static func body() -> Font { .system(size: 16, weight: .regular) }
    static func bodyRounded() -> Font { .system(size: 16, weight: .regular, design: .rounded) }

    // 辅助层级 — 粒度感
    static func caption() -> Font { .system(size: 15, weight: .regular, design: .rounded) }
    static func small() -> Font { .system(size: 13, weight: .regular, design: .rounded) }
    static func tiny() -> Font { .system(size: 11, weight: .medium, design: .rounded) }

    // 数据展示
    static func number() -> Font { .system(size: 36, weight: .bold, design: .rounded) }
    static func numberSmall() -> Font { .system(size: 24, weight: .bold, design: .rounded) }

    // 装饰文本
    static func serifTitle() -> Font { .system(size: 22, weight: .medium, design: .serif) }
    static func serifBody() -> Font { .system(size: 16, weight: .regular, design: .serif) }
}

// MARK: - App Spacing · 8px 基准 · 呼吸感
struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 28
    static let xxxxl: CGFloat = 32
    static let huge: CGFloat = 40

    static let pageMargin: CGFloat = 24
    static let cardInnerPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 28
}

// MARK: - Corner Radius · 粒度感
struct AppRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let full: CGFloat = 9999
}

// MARK: - Shadow Elevation · 层级感
struct AppShadow {
    // 低层 — 卡片悬浮
    static let low = (color: Color.black.opacity(0.04), radius: CGFloat(10), y: CGFloat(4))
    // 中层 — 弹出卡片
    static let medium = (color: Color.black.opacity(0.08), radius: CGFloat(16), y: CGFloat(6))
    // 高层 — 浮动元素
    static let high = (color: Color.black.opacity(0.12), radius: CGFloat(24), y: CGFloat(8))
}

// MARK: - Animation Duration · 质感
struct AppAnimation {
    static let fast: Double = 0.15
    static let normal: Double = 0.25
    static let slow: Double = 0.35
}

// MARK: - Card Modifier
struct WarmCard: ViewModifier {
    var cornerRadius: CGFloat = AppRadius.lg
    var shadow: (color: Color, radius: CGFloat, y: CGFloat) = AppShadow.low

    func body(content: Content) -> some View {
        content
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .shadow(color: shadow.color, radius: shadow.radius, x: 0, y: shadow.y)
    }
}

extension View {
    func warmCard(cornerRadius: CGFloat = AppRadius.lg) -> some View {
        modifier(WarmCard(cornerRadius: cornerRadius))
    }

    func warmCardStyle() -> some View {
        self
            .padding(AppSpacing.cardInnerPadding)
            .warmCard()
    }

    func elevatedCard() -> some View {
        self
            .padding(AppSpacing.cardInnerPadding)
            .modifier(WarmCard(cornerRadius: AppRadius.lg, shadow: AppShadow.medium))
    }
}

// MARK: - Primary Button Style
struct WarmPrimaryButtonStyle: ButtonStyle {
    var isLoading: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(isLoading ? 0.6 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Soft Section Header
struct SectionHeader: View {
    let title: String
    let icon: String?

    init(_ title: String, icon: String? = nil) {
        self.title = title
        self.icon = icon
    }

    var body: some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppColors.primary)
            }
            Text(title)
                .font(AppFonts.headline())
                .foregroundColor(AppColors.textPrimary)
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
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
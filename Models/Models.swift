//
//  Models.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import SwiftUI

// MARK: - User
struct User: Codable, Identifiable {
    let id: Int
    let username: String
    var nickname: String?
    var avatar: String?
    var phone: String?
    let createdAt: String?

    var displayName: String {
        nickname ?? username
    }
}

// MARK: - Mood Record
struct MoodRecord: Codable, Identifiable {
    let id: Int
    let mood: Int
    let tags: [String]?
    let note: String?
    let images: [String]?  // 图片URL列表
    let recordDate: String
    let recordTime: String
    var consecutiveDays: Int?

    // 新增：关联的配置信息
    let moodConfig: MoodConfig?
    let tagConfigs: [TagConfigWithCategory]?

    var moodType: MoodType {
        MoodType(rawValue: mood) ?? .neutral
    }

    var formattedTime: String {
        // 从 "HH:mm:ss" 转换为 "HH:mm"
        if recordTime.count >= 5 {
            return String(recordTime.prefix(5))
        }
        return recordTime
    }

    var hasImages: Bool {
        guard let images = images else { return false }
        return !images.isEmpty
    }

    var imageCount: Int {
        images?.count ?? 0
    }

    // 优先使用配置，fallback到枚举
    var displayMoodConfig: MoodConfig {
        if let config = moodConfig {
            return config
        }
        // Fallback：基于mood整数创建默认配置
        return MoodConfig.fallback(for: mood)
    }

    var displayTagConfigs: [TagConfigWithCategory] {
        tagConfigs ?? []
    }
}

// MARK: - Mood Type (DEPRECATED - 保留用于向后兼容)
// 注意：此枚举已废弃，新代码请使用 MoodConfig
enum MoodType: Int, CaseIterable, Codable {
    case sad = 1
    case low = 2
    case neutral = 3
    case calm = 4
    case happy = 5

    var name: String {
        switch self {
        case .happy: return "开心"
        case .calm: return "平静"
        case .neutral: return "一般"
        case .low: return "低落"
        case .sad: return "难过"
        }
    }

    var emoji: String {
        switch self {
        case .happy: return "😄"
        case .calm: return "🙂"
        case .neutral: return "😐"
        case .low: return "😔"
        case .sad: return "😢"
        }
    }

    var score: Int {
        return rawValue
    }
}

// MARK: - Mood Config (新配置系统)
struct MoodConfig: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let icon: String
    let iconType: IconType
    let color: String
    let score: Int
    let isSystem: Bool
    let sortOrder: Int

    enum IconType: String, Codable {
        case sfSymbol = "sf_symbol"
        case emoji = "emoji"
    }

    var colorValue: Color {
        Color(hex: color)
    }

    // 用于在UI中显示图标
    var displayIcon: String {
        // 如果是SF Symbol，返回图标名称
        // 如果是emoji，直接返回emoji
        return icon
    }

    // Fallback方法：基于mood整数创建默认配置
    static func fallback(for score: Int) -> MoodConfig {
        switch score {
        case 1:
            return MoodConfig(id: 1, name: "难过", icon: "cloud.heavyrain.fill", iconType: .sfSymbol, color: "#5C7AEA", score: 1, isSystem: true, sortOrder: 5)
        case 2:
            return MoodConfig(id: 2, name: "低落", icon: "cloud.rain.fill", iconType: .sfSymbol, color: "#9B89B3", score: 2, isSystem: true, sortOrder: 4)
        case 3:
            return MoodConfig(id: 3, name: "一般", icon: "minus.circle.fill", iconType: .sfSymbol, color: "#B8B8B8", score: 3, isSystem: true, sortOrder: 3)
        case 4:
            return MoodConfig(id: 4, name: "平静", icon: "leaf.fill", iconType: .sfSymbol, color: "#6BCB77", score: 4, isSystem: true, sortOrder: 2)
        case 5:
            return MoodConfig(id: 5, name: "开心", icon: "face.smiling", iconType: .sfSymbol, color: "#FFD93D", score: 5, isSystem: true, sortOrder: 1)
        default:
            return MoodConfig(id: 3, name: "一般", icon: "minus.circle.fill", iconType: .sfSymbol, color: "#B8B8B8", score: 3, isSystem: true, sortOrder: 3)
        }
    }
}

// MARK: - Tag Category
struct TagCategory: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let icon: String?
    let color: String?
    var tags: [TagConfig]
    let isSystem: Bool
    let sortOrder: Int

    var colorValue: Color? {
        guard let color = color else { return nil }
        return Color(hex: color)
    }
}

// MARK: - Tag Config
struct TagConfig: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let icon: String?
    let categoryId: Int?
    let isSystem: Bool
    let sortOrder: Int
}

// MARK: - Tag Config With Category (用于记录响应)
struct TagConfigWithCategory: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let icon: String?
    let categoryId: Int?
    let categoryName: String?
    let categoryColor: String?
    let isSystem: Bool
    let sortOrder: Int?

    var colorValue: Color? {
        guard let color = categoryColor else { return nil }
        return Color(hex: color)
    }
}

// MARK: - Configuration Response Models

// 心情配置响应
struct MoodConfigResponse: Codable {
    let system: [MoodConfig]
    let custom: [MoodConfig]
}

// 标签配置响应
struct TagConfigResponse: Codable {
    let categories: [TagCategory]
    let uncategorized: [TagConfig]
}

// SF Symbols图标响应
struct IconCategory: Codable {
    let name: String
    let icons: [String]
}

struct IconsResponse: Codable {
    let categories: [IconCategory]
}

// MARK: - Tag (Legacy - 保留用于向后兼容)
struct Tag: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let icon: String?
    let category: String?
    let sortOrder: Int?
    let isActive: Bool?
}

// MARK: - Calendar Day
struct CalendarDay: Codable, Identifiable {
    var id: String { date }
    let date: String
    let avgMood: Double?
    let recordCount: Int
    let mainMood: Int?
}

// MARK: - Day Detail
struct DayDetail: Codable {
    let date: String
    let avgMood: Double?
    let records: [MoodRecord]
}

// MARK: - Stats Summary
struct StatsSummary: Codable {
    let consecutiveDays: Int
    let totalDays: Int
    let totalRecords: Int
    let weekStats: MoodStats
    let monthStats: MoodStats
}

struct MoodStats: Codable {
    let avgMood: Double
    let distribution: [String: Int]

    func count(for mood: MoodType) -> Int {
        return distribution[String(mood.rawValue)] ?? 0
    }
}

// MARK: - Weekly Report
struct WeeklyReport: Codable, Identifiable {
    let id: Int
    let weekStart: String
    let weekEnd: String
    let avgMood: Double?
    let lastWeekAvgMood: Double?
    let moodTrend: String?
    let recordCount: Int?
    let moodDistribution: [String: Int]?
    let dailyMoods: [DailyMood]?
    let topTags: [String]?
    let aiInsight: String?
    let aiEncouragement: String?
    let aiSuggestion: String?

    var weekRangeText: String {
        let startComponents = weekStart.split(separator: "-")
        let endComponents = weekEnd.split(separator: "-")
        if startComponents.count >= 3, endComponents.count >= 3 {
            return "\(startComponents[1]).\(startComponents[2]) - \(endComponents[1]).\(endComponents[2])"
        }
        return "\(weekStart) - \(weekEnd)"
    }

    var trendIcon: String {
        switch moodTrend {
        case "up": return "↑"
        case "down": return "↓"
        default: return "→"
        }
    }

    var trendDiff: Double {
        guard let current = avgMood, let last = lastWeekAvgMood else { return 0 }
        return current - last
    }
}

struct DailyMood: Codable {
    let date: String
    let avgMood: Double
}

// MARK: - API Response
struct APIResponse<T: Codable>: Codable {
    let code: Int
    let message: String
    let data: T?
    let timestamp: Int64?

    var isSuccess: Bool {
        return code == 200
    }
}

// MARK: - Token Response
struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int

    enum CodingKeys: String, CodingKey {
        case accessToken
        case refreshToken
        case expiresIn
    }
}

// MARK: - Auth Response (包含用户信息)
struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let userId: Int
    let username: String
    let nickname: String?
}

// MARK: - Request DTOs
struct LoginRequest: Codable {
    let username: String
    let password: String
}

struct RegisterRequest: Codable {
    let username: String
    let password: String
    let nickname: String?
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

struct CreateMoodRequest: Codable {
    let mood: Int
    let tags: [String]?
    let note: String?
    let images: [String]?  // 图片URL列表
}

struct UpdateProfileRequest: Codable {
    let nickname: String?
    let avatar: String?
}

// MARK: - Config Request DTOs

struct CreateMoodConfigRequest: Codable {
    let name: String
    let icon: String
    let iconType: String
    let color: String
    let score: Int
}

struct UpdateMoodConfigRequest: Codable {
    let name: String?
    let icon: String?
    let iconType: String?
    let color: String?
    let score: Int?
}

struct CreateTagConfigRequest: Codable {
    let name: String
    let icon: String?
    let categoryId: Int?
}

struct UpdateTagConfigRequest: Codable {
    let name: String?
    let icon: String?
    let categoryId: Int?
}

struct CreateTagCategoryRequest: Codable {
    let name: String
    let icon: String?
    let color: String?
}

struct UpdateTagCategoryRequest: Codable {
    let name: String?
    let icon: String?
    let color: String?
}

// MARK: - Pagination Models

// 分页结果
struct PageResult<T: Codable>: Codable {
    let records: [T]
    let total: Int
    let page: Int
    let pageSize: Int
    let totalPages: Int
    let hasNext: Bool
    let hasPrevious: Bool

    var isEmpty: Bool {
        records.isEmpty
    }
}

// 搜索心情记录请求
struct SearchMoodRequest: Codable {
    let page: Int
    let pageSize: Int
    let startDate: String?
    let endDate: String?
    let mood: Int?
    let tags: [String]?

    init(page: Int = 1, pageSize: Int = 20, startDate: String? = nil, endDate: String? = nil, mood: Int? = nil, tags: [String]? = nil) {
        self.page = page
        self.pageSize = pageSize
        self.startDate = startDate
        self.endDate = endDate
        self.mood = mood
        self.tags = tags
    }
}

// MARK: - Advanced Statistics Models

// 趋势分析数据点
struct TrendDataPoint: Codable, Identifiable {
    var id: String { date }
    let date: String
    let value: Double?  // 改为可选类型，处理后端返回null的情况
    let count: Int
    let label: String

    // 提供默认值0.0用于显示
    var displayValue: Double {
        value ?? 0.0
    }
}

// 趋势分析响应
struct TrendAnalysisResponse: Codable {
    let dataPoints: [TrendDataPoint]
    let trend: String  // up/down/stable
    let changeRate: Double
    let average: Double
    let max: Double
    let min: Double
    let predictedValue: Double?

    var trendIcon: String {
        switch trend {
        case "up": return "↑"
        case "down": return "↓"
        default: return "→"
        }
    }

    var trendDescription: String {
        switch trend {
        case "up": return "上升"
        case "down": return "下降"
        default: return "稳定"
        }
    }
}

// 时段数据
struct TimeSlotData: Codable {
    let avgMood: Double
    let count: Int
    let mostFrequentMood: String
}

// 时段统计
struct TimeSlotStats: Codable {
    let morning: TimeSlotData
    let afternoon: TimeSlotData
    let evening: TimeSlotData
    let night: TimeSlotData

    var chartData: [(slot: String, avg: Double, count: Int)] {
        [
            ("早晨", morning.avgMood, morning.count),
            ("下午", afternoon.avgMood, afternoon.count),
            ("傍晚", evening.avgMood, evening.count),
            ("夜晚", night.avgMood, night.count)
        ]
    }
}

// 工作日vs周末统计
struct WorkdayWeekendStats: Codable {
    let workdayAvg: Double
    let weekendAvg: Double
    let difference: Double
    let betterPeriod: String  // workday/weekend

    var betterPeriodText: String {
        betterPeriod == "workday" ? "工作日" : "周末"
    }
}

// 标签统计
struct TagStats: Codable, Identifiable {
    var id: String { tag }
    let tag: String
    let count: Int
    let avgMood: Double
    let percentage: Double
}

// 异常日期数据
struct AnomalyDate: Codable, Identifiable {
    var id: String { date }
    let date: String
    let mood: Int
    let previousMood: Int
    let change: Int
    let reason: String
}

// 高级统计响应
struct AdvancedStatsResponse: Codable {
    let timeSlotStats: TimeSlotStats
    let workdayWeekendStats: WorkdayWeekendStats
    let tagStats: [TagStats]
    let moodDistribution: [String: Int]
    let volatilityIndex: Double
    let bestTimeSlot: String
    let topTags: [String]
    let anomalyDates: [AnomalyDate]

    var bestTimeSlotText: String {
        switch bestTimeSlot {
        case "morning": return "早晨"
        case "afternoon": return "下午"
        case "evening": return "傍晚"
        case "night": return "夜晚"
        default: return "未知"
        }
    }

    var volatilityDescription: String {
        if volatilityIndex < 20 {
            return "非常稳定"
        } else if volatilityIndex < 40 {
            return "比较稳定"
        } else if volatilityIndex < 60 {
            return "有些波动"
        } else if volatilityIndex < 80 {
            return "波动较大"
        } else {
            return "起伏很大"
        }
    }
}

// 热力图单元格
struct HeatmapCell: Codable, Identifiable {
    var id: String { date }
    let date: String
    let value: Double?
    let count: Int
    let level: Int  // 0-4
    let color: String  // hex color

    var tooltip: String {
        if let value = value {
            return "\(date): \(String(format: "%.1f", value)) (\(count)条)"
        } else {
            return "\(date): 无记录"
        }
    }
}

// 热力图统计
struct HeatmapStats: Codable {
    let totalDays: Int
    let recordedDays: Int
    let coverageRate: Double
    let maxStreak: Int
    let currentStreak: Int
    let avgMood: Double
    let bestMonth: String
    let worstMonth: String

    var coverageDescription: String {
        "\(recordedDays)/\(totalDays)天 (\(String(format: "%.1f", coverageRate))%)"
    }
}

// 热力图响应
struct HeatmapDataResponse: Codable {
    let year: Int
    let startDate: String
    let endDate: String
    let cells: [HeatmapCell]
    let stats: HeatmapStats
}

// 对比统计响应
struct CompareStatsResponse: Codable {
    let current: AdvancedStatsResponse
    let previous: AdvancedStatsResponse
    let compareType: String  // week/month
}

// MARK: - Ranking Models

// 排行榜类型
enum RankingTypeEnum: String, CaseIterable {
    case consecutive = "consecutive"
    case total = "total"
    case weekly = "weekly"

    var title: String {
        switch self {
        case .consecutive: return "连续打卡榜"
        case .total: return "累计记录榜"
        case .weekly: return "本周活跃榜"
        }
    }

    var description: String {
        switch self {
        case .consecutive: return "谁能坚持得最久？"
        case .total: return "看看谁记录的天数最多"
        case .weekly: return "本周谁最积极？"
        }
    }

    var icon: String {
        switch self {
        case .consecutive: return "flame.fill"
        case .total: return "chart.bar.fill"
        case .weekly: return "star.fill"
        }
    }
}

// 排行榜用户项
struct RankingUserItem: Codable, Identifiable {
    var id: Int { userId }
    let rank: Int?
    let userId: Int
    let nickname: String?
    let avatar: String?
    let consecutiveDays: Int?
    let totalDays: Int?
    let totalRecords: Int?
    let weekAvgMood: Double?
    let monthAvgMood: Double?
    let isCurrentUser: Bool?
    let rankChange: Int?
    let achievementLevel: Int?
    let achievementTitle: String?

    var displayName: String {
        nickname ?? "用户\(userId)"
    }

    var achievementIcon: String {
        guard let level = achievementLevel else { return "🌱" }
        switch level {
        case 9: return "🏆"
        case 8: return "👑"
        case 7: return "💎"
        case 6: return "⭐️"
        case 5: return "🌟"
        case 4: return "✨"
        case 3: return "🔥"
        case 2: return "💪"
        case 1: return "🌱"
        default: return "🌱"
        }
    }
}

// 排行榜响应
struct RankingResponse: Codable {
    let rankingType: String
    let title: String
    let description: String
    let rankings: [RankingUserItem]
    let currentUserRanking: RankingUserItem?
    let totalParticipants: Int
    let updateTime: String
    let inRanking: Bool
}

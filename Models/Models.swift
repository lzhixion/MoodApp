//
//  Models.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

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
    let recordDate: String
    let recordTime: String
    var consecutiveDays: Int?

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
}

// MARK: - Mood Type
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

// MARK: - Tag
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
}

struct UpdateProfileRequest: Codable {
    let nickname: String?
    let avatar: String?
}

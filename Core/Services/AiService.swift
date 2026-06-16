//
//  AiService.swift
//  MoodApp
//
//  AI 服务 - 情绪分析、洞察、报告
//

import Foundation

class AiService {
    static let shared = AiService()
    private let networkManager = NetworkManager.shared

    private init() {}

    // MARK: - 情绪分析
    func analyzeMood(mood: Int, note: String, tags: [String], recordTime: String) async -> MoodAnalysisResult? {
        let body = AnalyzeMoodRequest(
            mood: mood,
            note: note,
            tags: tags.joined(separator: ","),
            recordTime: recordTime
        )

        do {
            let response: APIResponse<MoodAnalysisResult> = try await networkManager.request(
                endpoint: .analyzeMood, body: body
            )
            return response.data
        } catch {
            print("AI analysis failed: \(error)")
            return nil
        }
    }

    // MARK: - 智能洞察
    func fetchInsights(days: Int = 14, refresh: Bool = false) async -> [AIInsight] {
        do {
            let response: APIResponse<InsightsResponse> = try await networkManager.request(
                endpoint: .aiInsights(days: days, refresh: refresh)
            )
            return response.data?.insights ?? []
        } catch {
            print("Failed to fetch insights: \(error)")
            return []
        }
    }

    // MARK: - 生成报告
    func generateReport(type: String, startDate: String, endDate: String) async -> AIReport? {
        let body = GenerateReportRequest(
            type: type,
            startDate: startDate,
            endDate: endDate
        )

        do {
            let response: APIResponse<AIReport> = try await networkManager.request(
                endpoint: .aiGenerateReport, body: body
            )
            return response.data
        } catch {
            print("Report generation failed: \(error)")
            return nil
        }
    }

    // MARK: - 每日问候
    func fetchDailyGreeting() async -> DailyGreeting? {
        do {
            let response: APIResponse<DailyGreeting> = try await networkManager.request(
                endpoint: .dailyGreeting
            )
            return response.data
        } catch {
            print("Daily greeting fetch failed: \(error)")
            return nil
        }
    }
}

// MARK: - Request DTOs

struct AnalyzeMoodRequest: Codable {
    let mood: Int
    let note: String
    let tags: String
    let recordTime: String
}

struct GenerateReportRequest: Codable {
    let type: String
    let startDate: String
    let endDate: String
}

// MARK: - Response Models

struct DailyGreeting: Codable {
    let greeting: String?
    let subtitle: String?
    let moodHint: String?
    let streak: Int?
    let recordCount: Int?
    let fallback: Bool?
}

struct MoodAnalysisResult: Codable {
    let sentiment: String?
    let emotions: [String]?
    let keywords: [String]?
    let response: String?
    let suggestedTags: [String]?
    let skipped: Bool?
    let error: Bool?
    let message: String?
}

struct AIInsight: Codable, Identifiable {
    var id: String { "\(type)-\(title)" }
    let type: String
    let icon: String
    let title: String
    let description: String
}

struct InsightsResponse: Codable {
    let insights: [AIInsight]
    let generatedAt: String?
}

struct AIReport: Codable, Identifiable {
    var id: String { UUID().uuidString }
    let title: String?
    let summary: String?
    let highlights: [AIHighlight]?
    let insights: [AIReportInsight]?
    let suggestions: [String]?
    let encouragement: String?
    let avgMood: Double?
    let recordCount: Int?
    let periodStart: String?
    let periodEnd: String?
    let error: Bool?
    let message: String?
}

struct AIHighlight: Codable, Identifiable {
    var id: String { day ?? UUID().uuidString }
    let day: String?
    let description: String?
}

struct AIReportInsight: Codable, Identifiable {
    var id: String { title ?? UUID().uuidString }
    let title: String?
    let description: String?
}
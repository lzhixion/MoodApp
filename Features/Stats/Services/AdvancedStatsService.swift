//
//  AdvancedStatsService.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation

class AdvancedStatsService {
    static let shared = AdvancedStatsService()

    private init() {}

    // MARK: - Get Trend Analysis
    func getTrendAnalysis(period: String = "month") async throws -> TrendAnalysisResponse {
        print("📈 [AdvancedStatsService] Requesting trend analysis with period: \(period)")

        let response: APIResponse<TrendAnalysisResponse> = try await NetworkManager.shared.request(
            endpoint: .advancedTrend(period: period)
        )

        print("📈 [AdvancedStatsService] Response code: \(response.code), message: \(response.message)")

        guard let data = response.data else {
            print("❌ [AdvancedStatsService] Trend data is nil")
            throw APIError.serverError(response.code, response.message)
        }

        print("✅ [AdvancedStatsService] Successfully received trend analysis")
        print("   - Data points: \(data.dataPoints.count)")
        print("   - Trend: \(data.trend)")
        print("   - Average: \(data.average)")

        return data
    }

    // MARK: - Get Advanced Stats
    func getAdvancedStats(startDate: String? = nil, endDate: String? = nil) async throws -> AdvancedStatsResponse {
        print("📊 [AdvancedStatsService] Requesting advanced stats with startDate: \(startDate ?? "nil"), endDate: \(endDate ?? "nil")")

        let response: APIResponse<AdvancedStatsResponse> = try await NetworkManager.shared.request(
            endpoint: .advancedDetailed(startDate: startDate, endDate: endDate)
        )

        print("📊 [AdvancedStatsService] Response code: \(response.code), message: \(response.message)")

        guard let data = response.data else {
            print("❌ [AdvancedStatsService] Response data is nil")
            throw APIError.serverError(response.code, response.message)
        }

        print("✅ [AdvancedStatsService] Successfully received advanced stats")
        print("   - TimeSlot morning avgMood: \(data.timeSlotStats.morning.avgMood)")
        print("   - TagStats count: \(data.tagStats.count)")
        print("   - Volatility: \(data.volatilityIndex)")

        return data
    }

    // MARK: - Get Heatmap Data
    func getHeatmapData(year: Int) async throws -> HeatmapDataResponse {
        print("🔥 [AdvancedStatsService] Requesting heatmap data for year: \(year)")

        let response: APIResponse<HeatmapDataResponse> = try await NetworkManager.shared.request(
            endpoint: .advancedHeatmap(year: year)
        )

        print("🔥 [AdvancedStatsService] Response code: \(response.code), message: \(response.message)")

        guard let data = response.data else {
            print("❌ [AdvancedStatsService] Heatmap data is nil")
            throw APIError.serverError(response.code, response.message)
        }

        print("✅ [AdvancedStatsService] Successfully received heatmap data")
        print("   - Cells: \(data.cells.count)")
        print("   - Total days: \(data.stats.totalDays)")

        return data
    }

    // MARK: - Get Compare Stats
    func getCompareStats(compareType: String = "week") async throws -> CompareStatsResponse {
        let response: APIResponse<CompareStatsResponse> = try await NetworkManager.shared.request(
            endpoint: .advancedCompare(compareType: compareType)
        )
        guard let data = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return data
    }
}

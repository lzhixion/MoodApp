//
//  AdvancedStatsViewModel.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation
import Combine

@MainActor
class AdvancedStatsViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var trendData: TrendAnalysisResponse?
    @Published var advancedStats: AdvancedStatsResponse?
    @Published var heatmapData: HeatmapDataResponse?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // Period selection
    @Published var trendPeriod: String = "month"
    @Published var heatmapYear: Int = Calendar.current.component(.year, from: Date())

    // MARK: - Private Properties
    private let statsService = AdvancedStatsService.shared

    // MARK: - Computed Properties
    var trendDescription: String {
        guard let trend = trendData else { return "暂无数据" }
        let direction = trend.trendDescription
        let change = abs(trend.changeRate)
        return "\(direction) \(String(format: "%.1f", change))%"
    }

    var volatilityDescription: String {
        guard let stats = advancedStats else { return "暂无数据" }
        return stats.volatilityDescription
    }

    var coverageDescription: String {
        guard let stats = heatmapData?.stats else { return "暂无数据" }
        return stats.coverageDescription
    }

    var bestTimeSlot: String {
        advancedStats?.bestTimeSlot ?? ""
    }

    var moodDistribution: [String: Int] {
        advancedStats?.moodDistribution ?? [:]
    }

    var tagStats: [TagStats] {
        advancedStats?.tagStats ?? []
    }

    var timeSlotStats: TimeSlotStats? {
        advancedStats?.timeSlotStats
    }

    var heatmapCells: [HeatmapCell] {
        heatmapData?.cells ?? []
    }

    // MARK: - Methods

    func loadData() async {
        isLoading = true
        errorMessage = nil

        var errors: [String] = []

        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                do {
                    try await self.loadTrendData()
                } catch {
                    print("⚠️ [ViewModel] Trend data load failed: \(error)")
                    errors.append("趋势数据")
                }
            }
            group.addTask {
                do {
                    try await self.loadAdvancedStats()
                } catch {
                    print("⚠️ [ViewModel] Advanced stats load failed: \(error)")
                    errors.append("高级统计")
                }
            }
            group.addTask {
                do {
                    try await self.loadHeatmapData()
                } catch {
                    print("⚠️ [ViewModel] Heatmap data load failed: \(error)")
                    errors.append("热力图")
                }
            }
        }

        isLoading = false

        // 只有当所有数据都加载失败时才显示错误
        if errors.count == 3 {
            errorMessage = "加载失败，请重试"
        } else if !errors.isEmpty {
            // 部分数据加载失败，只在控制台记录
            print("⚠️ [ViewModel] Partial load failures: \(errors.joined(separator: ", "))")
        }
    }

    func loadTrendData() async throws {
        print("📈 [ViewModel] Loading trend data...")
        trendData = try await statsService.getTrendAnalysis(period: trendPeriod)
        print("✅ [ViewModel] Trend data loaded successfully")
    }

    func loadAdvancedStats() async throws {
        print("📊 [ViewModel] Loading advanced stats...")
        advancedStats = try await statsService.getAdvancedStats()
        print("✅ [ViewModel] Advanced stats loaded successfully")
    }

    func loadHeatmapData() async throws {
        print("🔥 [ViewModel] Loading heatmap data...")
        heatmapData = try await statsService.getHeatmapData(year: heatmapYear)
        print("✅ [ViewModel] Heatmap data loaded successfully")
    }

    func changeTrendPeriod(_ period: String) async {
        trendPeriod = period
        try? await loadTrendData()
    }

    func changeHeatmapYear(_ year: Int) async {
        heatmapYear = year
        try? await loadHeatmapData()
    }
}

//
//  StatsViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import Combine

@MainActor
class StatsViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var summary: StatsSummary?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Computed Properties
    var consecutiveDays: Int {
        summary?.consecutiveDays ?? 0
    }

    var totalDays: Int {
        summary?.totalDays ?? 0
    }

    var weekAvgMood: Double {
        summary?.weekStats.avgMood ?? 0
    }

    var monthAvgMood: Double {
        summary?.monthStats.avgMood ?? 0
    }

    // MARK: - Private Properties
    private let moodService = MoodService.shared

    // MARK: - Methods

    func loadStats() async {
        isLoading = true
        errorMessage = nil

        do {
            summary = try await moodService.getStatsSummary()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "加载失败"
        }

        isLoading = false
    }

    func moodCount(_ mood: MoodType, stats: MoodStats?) -> Int {
        stats?.count(for: mood) ?? 0
    }

    func maxCount(stats: MoodStats?) -> Int {
        guard let stats = stats else { return 1 }
        let counts = MoodType.allCases.map { stats.count(for: $0) }
        return max(counts.max() ?? 1, 1)
    }

    func totalCount(stats: MoodStats?) -> Int {
        guard let stats = stats else { return 0 }
        return MoodType.allCases.reduce(0) { $0 + stats.count(for: $1) }
    }
}

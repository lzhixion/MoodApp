//
//  RankingViewModel.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation
import Combine

@MainActor
class RankingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var rankings: [RankingUserItem] = []
    @Published var currentUserRanking: RankingUserItem?
    @Published var selectedType: RankingTypeEnum = .consecutive
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    @Published var showError = false

    // MARK: - Properties
    private(set) var totalParticipants: Int = 0
    private(set) var updateTime: String = ""
    private(set) var inRanking: Bool = false
    private var currentPage = 1
    private var hasMoreData = true
    private let pageSize = 50

    // MARK: - Load Rankings
    func loadRankings() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil
        currentPage = 1
        hasMoreData = true

        do {
            let response = try await NetworkManager.shared.getRanking(
                type: selectedType.rawValue,
                page: currentPage,
                pageSize: pageSize
            )

            rankings = response.rankings
            currentUserRanking = response.currentUserRanking
            totalParticipants = response.totalParticipants
            updateTime = response.updateTime
            inRanking = response.inRanking

            // 检查是否还有更多数据
            hasMoreData = rankings.count >= pageSize

        } catch let error as APIError {
            errorMessage = error.errorDescription
            showError = true
        } catch {
            errorMessage = "加载失败，请稍后重试"
            showError = true
        }

        isLoading = false
    }

    // MARK: - Load More
    func loadMore() async {
        guard !isLoadingMore && hasMoreData && !isLoading else { return }

        isLoadingMore = true
        currentPage += 1

        do {
            let response = try await NetworkManager.shared.getRanking(
                type: selectedType.rawValue,
                page: currentPage,
                pageSize: pageSize
            )

            // 追加新数据
            rankings.append(contentsOf: response.rankings)

            // 检查是否还有更多数据
            hasMoreData = response.rankings.count >= pageSize

        } catch {
            currentPage -= 1  // 失败时回退页码
        }

        isLoadingMore = false
    }

    // MARK: - Refresh
    func refreshRankings() async {
        await loadRankings()
    }

    // MARK: - Switch Type
    func switchType(_ type: RankingTypeEnum) async {
        guard type != selectedType else { return }
        selectedType = type
        await loadRankings()
    }

    // MARK: - Helper Methods
    func shouldLoadMore(currentItem item: RankingUserItem) -> Bool {
        guard let lastItem = rankings.last else { return false }
        return item.id == lastItem.id && hasMoreData
    }

    func getRankMedal(for rank: Int?) -> String {
        guard let rank = rank else { return "" }
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return ""
        }
    }

    func formatUpdateTime() -> String {
        // 格式化更新时间为相对时间
        guard !updateTime.isEmpty else { return "" }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        if let date = formatter.date(from: updateTime) {
            let interval = Date().timeIntervalSince(date)
            let minutes = Int(interval / 60)

            if minutes < 1 {
                return "刚刚更新"
            } else if minutes < 60 {
                return "\(minutes)分钟前更新"
            } else {
                let hours = minutes / 60
                if hours < 24 {
                    return "\(hours)小时前更新"
                } else {
                    return formatter.string(from: date)
                }
            }
        }

        return updateTime
    }
}

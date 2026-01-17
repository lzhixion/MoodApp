//
//  RankingView.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import SwiftUI

struct RankingView: View {
    @StateObject private var viewModel = RankingViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // 排行榜类型选择器
                    rankingTypeSelector
                        .padding(.horizontal)
                        .padding(.top, 8)

                    // 内容区域
                    if viewModel.isLoading && viewModel.rankings.isEmpty {
                        loadingView
                    } else if viewModel.rankings.isEmpty {
                        emptyView
                    } else {
                        rankingList
                    }
                }
            }
            .navigationTitle("排行榜")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray.opacity(0.6))
                    }
                }
            }
            .task {
                await viewModel.loadRankings()
            }
            .alert("提示", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "未知错误")
            }
        }
    }

    // MARK: - Ranking Type Selector
    private var rankingTypeSelector: some View {
        HStack(spacing: 12) {
            ForEach(RankingTypeEnum.allCases, id: \.self) { type in
                Button {
                    Task {
                        await viewModel.switchType(type)
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: type.icon)
                            .font(.system(size: 20))

                        Text(type.title)
                            .font(.system(size: 13, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        viewModel.selectedType == type
                            ? AppColors.primary.opacity(0.15)
                            : Color.clear
                    )
                    .foregroundColor(
                        viewModel.selectedType == type
                            ? AppColors.primary
                            : .gray
                    )
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                viewModel.selectedType == type
                                    ? AppColors.primary
                                    : Color.gray.opacity(0.2),
                                lineWidth: viewModel.selectedType == type ? 2 : 1
                            )
                    )
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Ranking List
    private var rankingList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // 统计信息头部
                statsHeader
                    .padding(.horizontal)
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                // 当前用户排名卡片
                if let currentUser = viewModel.currentUserRanking {
                    currentUserCard(currentUser)
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                }

                // 排行榜列表
                ForEach(Array(viewModel.rankings.enumerated()), id: \.element.id) { index, item in
                    RankingItemCard(
                        item: item,
                        rankingType: viewModel.selectedType,
                        isCurrentUser: item.isCurrentUser == true
                    )
                    .padding(.horizontal)
                    .padding(.vertical, 4)
                    .onAppear {
                        if viewModel.shouldLoadMore(currentItem: item) {
                            Task {
                                await viewModel.loadMore()
                            }
                        }
                    }

                    if index < viewModel.rankings.count - 1 {
                        Divider()
                            .padding(.leading, 70)
                    }
                }

                // 加载更多指示器
                if viewModel.isLoadingMore {
                    HStack {
                        ProgressView()
                            .padding()
                    }
                }
            }
        }
        .refreshable {
            await viewModel.refreshRankings()
        }
    }

    // MARK: - Stats Header
    private var statsHeader: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.selectedType.description)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 12))
                        Text("\(viewModel.totalParticipants)人参与")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray.opacity(0.8))
                }

                Spacer()

                Text(viewModel.formatUpdateTime())
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Current User Card
    private func currentUserCard(_ user: RankingUserItem) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("我的排名")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }

            HStack(spacing: 16) {
                // 头像
                AsyncImage(url: URL(string: user.avatar ?? "")) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        if let rank = user.rank {
                            Text("第\(rank)名")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        } else {
                            Text("未上榜")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                        }

                        if let title = user.achievementTitle {
                            Text(user.achievementIcon)
                            Text(title)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }

                    statsText(for: user)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.85))
                }

                Spacer()
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [AppColors.primary, AppColors.primary.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: AppColors.primary.opacity(0.3), radius: 10, x: 0, y: 4)
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("加载中...")
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Empty View
    private var emptyView: some View {
        VStack(spacing: 16) {
            Text("🏆")
                .font(.system(size: 60))

            Text("暂无排行数据")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)

            Text("快去记录心情吧")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helper Functions
    private func statsText(for item: RankingUserItem) -> Text {
        switch viewModel.selectedType {
        case .consecutive:
            return Text("连续 \(item.consecutiveDays ?? 0) 天 · 累计 \(item.totalDays ?? 0) 天")
        case .total:
            return Text("累计 \(item.totalDays ?? 0) 天 · \(item.totalRecords ?? 0) 条记录")
        case .weekly:
            let avgMood = item.weekAvgMood ?? 0.0
            return Text("本周平均心情 \(String(format: "%.1f", avgMood))")
        }
    }
}

// MARK: - Ranking Item Card
struct RankingItemCard: View {
    let item: RankingUserItem
    let rankingType: RankingTypeEnum
    let isCurrentUser: Bool

    var body: some View {
        HStack(spacing: 16) {
            // 排名
            rankView
                .frame(width: 40)

            // 头像
            AsyncImage(url: URL(string: item.avatar ?? "")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(.gray.opacity(0.3))
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(isCurrentUser ? AppColors.primary : Color.clear, lineWidth: 2)
            )

            // 信息
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.displayName)
                        .font(.system(size: 15, weight: isCurrentUser ? .semibold : .regular))
                        .foregroundColor(isCurrentUser ? AppColors.primary : .primary)

                    if isCurrentUser {
                        Text("(我)")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.primary)
                    }

                    if let title = item.achievementTitle {
                        Text(item.achievementIcon)
                            .font(.system(size: 14))
                        Text(title)
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                    }
                }

                statsText
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(.vertical, 8)
        .background(isCurrentUser ? AppColors.primary.opacity(0.05) : Color.clear)
        .cornerRadius(8)
    }

    private var rankView: some View {
        Group {
            if let rank = item.rank {
                ZStack {
                    if rank <= 3 {
                        Text(medalEmoji(for: rank))
                            .font(.system(size: 32))
                    } else {
                        Text("\(rank)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }

    private var statsText: Text {
        switch rankingType {
        case .consecutive:
            return Text("连续 \(item.consecutiveDays ?? 0) 天")
        case .total:
            return Text("\(item.totalDays ?? 0) 天 · \(item.totalRecords ?? 0) 条")
        case .weekly:
            let avgMood = item.weekAvgMood ?? 0.0
            return Text("平均心情 \(String(format: "%.1f", avgMood))")
        }
    }

    private func medalEmoji(for rank: Int) -> String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return ""
        }
    }
}

#Preview {
    RankingView()
}

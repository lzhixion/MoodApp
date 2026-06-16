//
//  RankingView.swift
//  MoodApp
//
//  Updated - 设计 token 统一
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
                    rankingTypeSelector
                        .padding(.horizontal, AppSpacing.pageMargin)
                        .padding(.top, 8)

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
                            .foregroundColor(AppColors.textLight)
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
                    Task { await viewModel.switchType(type) }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: type.icon)
                            .font(.system(size: 22))
                        Text(type.title)
                            .font(AppFonts.small())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        viewModel.selectedType == type
                            ? AppColors.primary.opacity(0.12)
                            : Color.clear
                    )
                    .foregroundColor(
                        viewModel.selectedType == type
                            ? AppColors.primary
                            : AppColors.textSecondary
                    )
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .stroke(
                                viewModel.selectedType == type
                                    ? AppColors.primary
                                    : AppColors.divider,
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
                statsHeader
                    .padding(.horizontal, AppSpacing.pageMargin)
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                if let currentUser = viewModel.currentUserRanking {
                    currentUserCard(currentUser)
                        .padding(.horizontal, AppSpacing.pageMargin)
                        .padding(.bottom, 16)
                }

                ForEach(Array(viewModel.rankings.enumerated()), id: \.element.id) { index, item in
                    RankingItemCard(
                        item: item,
                        rankingType: viewModel.selectedType,
                        isCurrentUser: item.isCurrentUser == true
                    )
                    .padding(.horizontal, AppSpacing.pageMargin)
                    .padding(.vertical, 4)
                    .onAppear {
                        if viewModel.shouldLoadMore(currentItem: item) {
                            Task { await viewModel.loadMore() }
                        }
                    }

                    if index < viewModel.rankings.count - 1 {
                        Divider()
                            .foregroundColor(AppColors.divider)
                            .padding(.leading, 72)
                    }
                }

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
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)

                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 13))
                        Text("\(viewModel.totalParticipants)人参与")
                            .font(AppFonts.small())
                    }
                    .foregroundColor(AppColors.textLight)
                }

                Spacer()

                Text(viewModel.formatUpdateTime())
                    .font(AppFonts.small())
                    .foregroundColor(AppColors.textLight)
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.md)
    }

    // MARK: - Current User Card
    private func currentUserCard(_ user: RankingUserItem) -> some View {
        VStack(spacing: 14) {
            HStack {
                Text("我的排名")
                    .font(AppFonts.headline())
                    .foregroundColor(.white)
                Spacer()
            }

            HStack(spacing: 18) {
                AsyncImage(url: URL(string: user.avatar ?? "")) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(width: 52, height: 52)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        if let rank = user.rank {
                            Text("第\(rank)名")
                                .font(AppFonts.numberSmall())
                                .foregroundColor(.white)
                        } else {
                            Text("未上榜")
                                .font(AppFonts.subtitle())
                                .foregroundColor(.white.opacity(0.8))
                        }

                        if let title = user.achievementTitle {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.8))
                            Text(title)
                                .font(AppFonts.small())
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }

                    statsText(for: user)
                        .font(AppFonts.caption())
                        .foregroundColor(.white.opacity(0.85))
                }

                Spacer()
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .background(
            LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        .shadow(color: AppColors.primary.opacity(0.3), radius: 12, x: 0, y: 4)
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("加载中...")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Empty View
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "trophy")
                .font(.system(size: 48))
                .foregroundColor(AppColors.textLight)

            Text("暂无排行数据")
                .font(AppFonts.headline())
                .foregroundColor(AppColors.textSecondary)

            Text("快去记录心情吧")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textLight)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helper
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
        HStack(spacing: 18) {
            // Rank
            rankView
                .frame(width: 44)

            // Avatar
            AsyncImage(url: URL(string: item.avatar ?? "")) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(AppColors.textLight)
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(isCurrentUser ? AppColors.primary : Color.clear, lineWidth: 2)
            )

            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.displayName)
                        .font(.system(size: 16, weight: isCurrentUser ? .semibold : .regular))
                        .foregroundColor(isCurrentUser ? AppColors.primary : AppColors.textPrimary)

                    if isCurrentUser {
                        Text("(我)")
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.primary)
                    }

                    if let title = item.achievementTitle {
                        Image(systemName: "star")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.accentWarmYellow)
                        Text(title)
                            .font(AppFonts.tiny())
                            .foregroundColor(AppColors.textSecondary)
                    }
                }

                statsText
                    .font(AppFonts.small())
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()
        }
        .padding(.vertical, 10)
        .background(isCurrentUser ? AppColors.primary.opacity(0.05) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))
    }

    private var rankView: some View {
        Group {
            if let rank = item.rank {
                if rank <= 3 {
                    ZStack {
                        Circle()
                            .fill(rankColor(for: rank).opacity(0.15))
                            .frame(width: 36, height: 36)
                        Text("\(rank)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(rankColor(for: rank))
                    }
                } else {
                    Text("\(rank)")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
    }

    private func rankColor(for rank: Int) -> Color {
        switch rank {
        case 1: return AppColors.medalGold
        case 2: return AppColors.medalSilver
        case 3: return AppColors.medalBronze
        default: return AppColors.textSecondary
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
}

#Preview {
    RankingView()
}
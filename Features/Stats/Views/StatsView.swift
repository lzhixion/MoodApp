//
//  StatsView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 记录统计卡片
                recordStatsCard

                // 本周心情
                weekMoodCard

                // 本月心情
                monthMoodCard

                // 底部占位空间，确保滚动时内容不被TabBar遮挡
                Spacer()
                    .frame(height: 100)
            }
            .padding(AppSpacing.pageMargin)
        }
        .background(AppColors.background)
        .navigationTitle("心情统计")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 12) {
                    // 排行榜
                    NavigationLink(destination: RankingView()) {
                        HStack(spacing: 4) {
                            Text("排行")
                                .font(.caption)
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.caption)
                        }
                    }

                    // 高级统计
                    if #available(iOS 16.0, *) {
                        NavigationLink(destination: AdvancedStatsView()) {
                            HStack(spacing: 4) {
                                Text("高级")
                                    .font(.caption)
                                Image(systemName: "chart.bar.xaxis")
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.loadStats()
        }
        .refreshable {
            await viewModel.loadStats()
        }
    }

    // MARK: - Record Stats Card
    private var recordStatsCard: some View {
        HStack(spacing: 20) {
            // 连续记录（放大加粗）
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text("🔥")
                        .font(.system(size: 28))
                    Text("\(viewModel.consecutiveDays)")
                        .font(.system(size: 40, weight: .heavy))
                        .foregroundColor(AppColors.primary)
                }
                Text("连续记录")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)

                // 新增说明文字
                Text("已坚持 \(viewModel.consecutiveDays) 天")
                    .font(.system(size: 11))
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 60)

            // 累计记录
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text("📝")
                        .font(.system(size: 24))
                    Text("\(viewModel.totalDays)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppColors.secondary)
                }
                Text("累计记录")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - Week Mood Card
    private var weekMoodCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("本周心情")
                    .font(AppFonts.title())
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                NavigationLink(destination: ReportListView()) {
                    HStack(spacing: 4) {
                        Text("查看周报")
                            .font(AppFonts.caption())
                        Image(systemName: "chevron.right")
                            .font(.caption)
                    }
                    .foregroundColor(AppColors.primary)
                }
            }

            // 心情分布
            MoodDistributionChart(
                stats: viewModel.summary?.weekStats,
                viewModel: viewModel
            )

            // 平均分（添加满分说明）
            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("平均心情分：\(viewModel.weekAvgMood.formatted1)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Text("满分5分")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - Month Mood Card
    private var monthMoodCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("本月心情")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            // 心情分布
            MoodDistributionChart(
                stats: viewModel.summary?.monthStats,
                viewModel: viewModel
            )

            // 平均分（添加满分说明）
            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("平均心情分：\(viewModel.monthAvgMood.formatted1)")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Text("满分5分")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Mood Distribution Chart
struct MoodDistributionChart: View {
    let stats: MoodStats?
    let viewModel: StatsViewModel

    var body: some View {
        VStack(spacing: 14) {  // 从12 → 14，增加间距
            ForEach(MoodType.allCases.reversed(), id: \.self) { mood in
                moodRow(for: mood)
            }

            // 总记录数提示
            if totalCount > 0 {
                HStack {
                    Spacer()
                    Text("共 \(totalCount) 条记录")
                        .font(.system(size: 11))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.top, 4)
            }
        }
    }

    // MARK: - Mood Row
    private func moodRow(for mood: MoodType) -> some View {
        let count = viewModel.moodCount(mood, stats: stats)
        let totalCount = viewModel.totalCount(stats: stats)
        let maxCount = viewModel.maxCount(stats: stats)
        let percentage = totalCount > 0 ? Double(count) / Double(totalCount) * 100 : 0

        return HStack(spacing: 12) {
            Text(mood.emoji)
                .font(.system(size: 22))  // 从20 → 22
                .frame(width: 30)

            // 进度条（增加高度）
            GeometryReader { geometry in
                let width = maxCount > 0 ? CGFloat(count) / CGFloat(maxCount) * geometry.size.width : 0

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)  // 从4 → 6
                        .fill(AppColors.divider)
                        .frame(height: 28)  // 从20 → 28

                    RoundedRectangle(cornerRadius: 6)  // 从4 → 6
                        .fill(AppColors.moodColor(for: mood.rawValue))
                        .frame(width: width, height: 28)  // 从20 → 28
                }
            }
            .frame(height: 28)  // 从20 → 28

            // 显示次数和百分比
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(count)次")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                if totalCount > 0 {
                    Text("\(String(format: "%.0f", percentage))%")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .frame(width: 50, alignment: .trailing)  // 从40 → 50，容纳百分比
        }
    }

    private var totalCount: Int {
        viewModel.totalCount(stats: stats)
    }
}

#Preview {
    StatsView()
}

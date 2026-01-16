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
        NavigationStack {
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
            .task {
                await viewModel.loadStats()
            }
            .refreshable {
                await viewModel.loadStats()
            }
        }
    }

    // MARK: - Record Stats Card
    private var recordStatsCard: some View {
        HStack(spacing: 20) {
            // 连续记录
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text("🔥")
                        .font(.system(size: 24))
                    Text("\(viewModel.consecutiveDays)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppColors.primary)
                }
                Text("连续记录")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 50)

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

            // 平均分
            HStack {
                Spacer()
                Text("平均心情分：\(viewModel.weekAvgMood.formatted1)")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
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

            // 平均分
            HStack {
                Spacer()
                Text("平均心情分：\(viewModel.monthAvgMood.formatted1)")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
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
        VStack(spacing: 12) {
            ForEach(MoodType.allCases.reversed(), id: \.self) { mood in
                HStack(spacing: 12) {
                    Text(mood.emoji)
                        .font(.system(size: 20))
                        .frame(width: 30)

                    // 进度条
                    GeometryReader { geometry in
                        let count = viewModel.moodCount(mood, stats: stats)
                        let maxCount = viewModel.maxCount(stats: stats)
                        let width = maxCount > 0 ? CGFloat(count) / CGFloat(maxCount) * geometry.size.width : 0

                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppColors.divider)
                                .frame(height: 20)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppColors.moodColor(for: mood.rawValue))
                                .frame(width: width, height: 20)
                        }
                    }
                    .frame(height: 20)

                    Text("\(viewModel.moodCount(mood, stats: stats))次")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
    }
}

#Preview {
    StatsView()
}

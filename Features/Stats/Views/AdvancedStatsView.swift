//
//  AdvancedStatsView.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import SwiftUI
import Charts

@available(iOS 16.0, *)
struct AdvancedStatsView: View {
    @StateObject private var viewModel = AdvancedStatsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var aiInsights: [AIInsight] = []

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("加载中...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)

                        Text(error)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Button("重试") {
                            Task { await viewModel.loadData() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    AdvancedStatsContentView(viewModel: viewModel, aiInsights: $aiInsights)
                }
            }
            .background(AppColors.background)
            .navigationTitle("高级统计")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }
}

// MARK: - Content View
@available(iOS 16.0, *)
struct AdvancedStatsContentView: View {
    @ObservedObject var viewModel: AdvancedStatsViewModel
    @Binding var aiInsights: [AIInsight]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                // 概览卡片
                OverviewCard(viewModel: viewModel)

                // 周期选择器
                Picker("时间周期", selection: Binding(
                    get: { viewModel.trendPeriod },
                    set: { newValue in
                        Task {
                            await viewModel.changeTrendPeriod(newValue)
                        }
                    }
                )) {
                    Text("周").tag("week")
                    Text("月").tag("month")
                    Text("季").tag("quarter")
                    Text("年").tag("year")
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // 趋势图
                if let trend = viewModel.trendData {
                    TrendChartView(
                        dataPoints: trend.dataPoints,
                        period: viewModel.trendPeriod
                    )
                    .padding(.horizontal)
                }

                // 心情分布
                if !viewModel.moodDistribution.isEmpty {
                    MoodDistributionPieChart(
                        distribution: viewModel.moodDistribution
                    )
                    .padding(.horizontal)
                }

                // 时段分析
                if let timeSlot = viewModel.timeSlotStats {
                    TimeSlotStatsView(timeSlotStats: timeSlot)
                        .padding(.horizontal)
                }

                // 标签统计
                if !viewModel.tagStats.isEmpty {
                    TagStatsBarChart(tagStats: viewModel.tagStats)
                        .padding(.horizontal)
                }

                // 热力图
                if !viewModel.heatmapCells.isEmpty {
                    HeatmapCalendarView(
                        cells: viewModel.heatmapCells,
                        year: viewModel.heatmapYear
                    )
                    .padding(.horizontal)
                }

                // AI 智能洞察
                if !aiInsights.isEmpty {
                    VStack(alignment: .leading, spacing: AppSpacing.lg) {
                        SectionHeader("AI 智能洞察", icon: "sparkles")

                        VStack(spacing: AppSpacing.md) {
                            ForEach(aiInsights) { insight in
                                HStack(spacing: AppSpacing.lg) {
                                    Image(systemName: insight.icon)
                                        .font(.system(size: 20))
                                        .foregroundColor(AppColors.accentPurple)
                                        .frame(width: 40, height: 40)
                                        .background(AppColors.accentPurple.opacity(0.1))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(insight.title)
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            .foregroundColor(AppColors.textPrimary)
                                        Text(insight.description)
                                            .font(.system(size: 13))
                                            .foregroundColor(AppColors.textSecondary)
                                            .lineSpacing(2)
                                    }
                                    Spacer()
                                }
                                .padding(AppSpacing.lg)
                                .warmCard(cornerRadius: 14)
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)
                }

                // 底部占位空间
                Spacer()
                    .frame(height: 100)
            }
            .padding(.vertical)
        }
        .task {
            aiInsights = await AiService.shared.fetchInsights()
        }
    }
}

// MARK: - Overview Card
struct OverviewCard: View {
    @ObservedObject var viewModel: AdvancedStatsViewModel

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                StatItem(
                    title: "趋势",
                    value: viewModel.trendDescription,
                    icon: "chart.line.uptrend.xyaxis",
                    color: AppColors.info
                )

                Divider()
                    .frame(height: 60)

                StatItem(
                    title: "波动",
                    value: viewModel.volatilityDescription,
                    icon: "waveform",
                    color: AppColors.accentPurple
                )
            }

            Divider()

            HStack {
                StatItem(
                    title: "最佳时段",
                    value: timeSlotName(viewModel.bestTimeSlot),
                    icon: "clock.fill",
                    color: AppColors.primaryLight
                )

                Divider()
                    .frame(height: 60)

                StatItem(
                    title: "记录",
                    value: viewModel.coverageDescription,
                    icon: "calendar",
                    color: AppColors.moodCalmDeep
                )
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.lg)
        .padding(.horizontal, AppSpacing.pageMargin)
    }

    private func timeSlotName(_ slot: String) -> String {
        switch slot {
        case "morning": return "早晨"
        case "afternoon": return "下午"
        case "evening": return "傍晚"
        case "night": return "夜晚"
        default: return "未知"
        }
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(color)

            Text(title)
                .font(AppFonts.small())
                .foregroundColor(AppColors.textSecondary)

            Text(value)
                .font(AppFonts.caption())
                .fontWeight(.medium)
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview
@available(iOS 16.0, *)
#Preview {
    AdvancedStatsView()
}

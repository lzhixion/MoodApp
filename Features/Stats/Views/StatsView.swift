//
//  StatsView.swift
//  MoodApp
//
//  Updated - 呼吸感 + 粒度感优化
//

import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()
    @State private var aiInsights: [AIInsight] = []

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.sectionSpacing) {
                summaryCards
                distributionCard
                aiInsightsCard
                advancedStatsEntry
            }
            .padding(.horizontal, AppSpacing.pageMargin)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, 100)
        }
        .background(AppColors.background)
        .navigationTitle("统计")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadStats()
            aiInsights = await AiService.shared.fetchInsights()
        }
        .refreshable {
            await viewModel.loadStats()
            aiInsights = await AiService.shared.fetchInsights(refresh: true)
        }
    }

    // MARK: - Summary Cards
    private var summaryCards: some View {
        HStack(spacing: AppSpacing.md) {
            StatCard(
                icon: "flame.fill",
                iconColor: AppColors.primary,
                value: "\(viewModel.consecutiveDays)",
                label: "连续天数"
            )
            StatCard(
                icon: "calendar",
                iconColor: AppColors.accentBlueGray,
                value: "\(viewModel.totalDays)",
                label: "记录天数"
            )
            StatCard(
                icon: "chart.line.uptrend.xyaxis",
                iconColor: AppColors.moodCalmDeep,
                value: String(format: "%.1f", viewModel.weekAvgMood),
                label: "周平均"
            )
        }
    }

    // MARK: - Distribution Card
    private var distributionCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            SectionHeader("情绪分布", icon: "chart.pie")

            if let summary = viewModel.summary {
                let total = max(summary.weekStats.distribution.values.reduce(0, +), 1)
                VStack(spacing: AppSpacing.md) {
                    ForEach(1...5, id: \.self) { score in
                        let count = summary.weekStats.distribution[String(score)] ?? 0
                        let ratio = CGFloat(count) / CGFloat(total)

                        HStack(spacing: AppSpacing.md) {
                            Circle()
                                .fill(AppColors.moodColor(for: score))
                                .frame(width: 14, height: 14)

                            Text(MoodType(rawValue: score)?.name ?? "")
                                .font(AppFonts.caption())
                                .foregroundColor(AppColors.textSecondary)
                                .frame(width: 44, alignment: .leading)

                            GeometryReader { geo in
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(AppColors.moodColor(for: score).opacity(0.7))
                                    .frame(width: max(geo.size.width * ratio, 4))
                            }
                            .frame(height: 10)

                            Text("\(count)")
                                .font(AppFonts.small())
                                .foregroundColor(AppColors.textLight)
                                .frame(width: 32, alignment: .trailing)
                        }
                    }
                }
            } else {
                HStack { Spacer(); ProgressView(); Spacer() }
            }
        }
        .warmCardStyle()
    }

    // MARK: - AI Insights Card
    @ViewBuilder
    private var aiInsightsCard: some View {
        let validInsights = aiInsights.filter { $0.type != "not_enough_data" && $0.type != "error" }
        if !validInsights.isEmpty {
            NavigationLink(destination: AdvancedStatsView()) {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    HStack {
                        SectionHeader("AI 智能洞察", icon: "sparkles")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppColors.textLight)
                    }

                    ForEach(validInsights.prefix(3)) { insight in
                        HStack(spacing: AppSpacing.md) {
                            Image(systemName: insight.icon)
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.accentPurple)
                                .frame(width: 32, height: 32)
                                .background(AppColors.accentPurple.opacity(0.1))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 4) {
                                Text(insight.title)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(AppColors.textPrimary)
                                Text(insight.description)
                                    .font(AppFonts.caption())
                                    .foregroundColor(AppColors.textSecondary)
                                    .lineLimit(2)
                            }
                            Spacer()
                        }
                    }
                }
                .warmCardStyle()
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Advanced Stats Entry
    private var advancedStatsEntry: some View {
        NavigationLink(destination: AdvancedStatsView()) {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 22))
                    .foregroundColor(AppColors.accentPurple)
                    .frame(width: 44, height: 44)
                    .background(AppColors.accentPurple.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))

                VStack(alignment: .leading, spacing: 4) {
                    Text("高级统计")
                        .font(AppFonts.headline())
                        .foregroundColor(AppColors.textPrimary)
                    Text("趋势分析 · 时段统计 · 标签洞察")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textLight)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.textLight)
            }
            .padding(AppSpacing.cardInnerPadding)
            .warmCard(cornerRadius: AppRadius.lg)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 44, height: 44)
                .background(iconColor.opacity(0.12))
                .clipShape(Circle())

            Text(value)
                .font(AppFonts.numberSmall())
                .foregroundColor(AppColors.textPrimary)

            Text(label)
                .font(AppFonts.small())
                .foregroundColor(AppColors.textLight)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.xl)
        .warmCard()
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        StatsView()
    }
}

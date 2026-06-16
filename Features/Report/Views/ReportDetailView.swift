//
//  ReportDetailView.swift
//  MoodApp
//
//  Updated - 呼吸感 + 设计 token 统一
//

import SwiftUI

struct ReportDetailView: View {
    let reportId: Int
    @StateObject private var viewModel = ReportViewModel()
    @State private var aiReport: AIReport?
    @State private var isGeneratingAI: Bool = false

    var body: some View {
        Group {
            if viewModel.isLoadingDetail {
                LoadingView()
            } else if let report = viewModel.selectedReport {
                reportContent(report)
            } else {
                ErrorView(message: viewModel.errorMessage ?? "加载失败") {
                    Task {
                        await viewModel.loadReportDetail(id: reportId)
                    }
                }
            }
        }
        .navigationTitle("心情周报")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadReportDetail(id: reportId)
        }
    }

    private func reportContent(_ report: WeeklyReport) -> some View {
        ScrollView {
            VStack(spacing: AppSpacing.sectionSpacing) {
                headerSection(report)

                // AI 报告内容
                if let ar = aiReport, ar.error == nil {
                    if let title = ar.title {
                        Text(title)
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(AppColors.textPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, AppSpacing.xl)
                    }

                    if let summary = ar.summary {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            SectionHeader("本周总结", icon: "text.quote")
                            Text(summary)
                                .font(.system(size: 16, design: .serif))
                                .foregroundColor(AppColors.textPrimary)
                                .lineSpacing(7)
                        }
                        .warmCardStyle()
                    }

                    if let highlights = ar.highlights, !highlights.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            SectionHeader("高光时刻", icon: "star.fill")
                            ForEach(highlights) { h in
                                HStack(spacing: AppSpacing.md) {
                                    Text(h.day ?? "")
                                        .font(AppFonts.caption().weight(.semibold))
                                        .foregroundColor(AppColors.primary)
                                        .frame(width: 40, alignment: .leading)
                                    Text(h.description ?? "")
                                        .font(AppFonts.bodyRounded())
                                        .foregroundColor(AppColors.textSecondary)
                                }
                            }
                        }
                        .warmCardStyle()
                    }

                    if let insights = ar.insights, !insights.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            SectionHeader("深度洞察", icon: "sparkles")
                            ForEach(insights) { insight in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(insight.title ?? "")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    Text(insight.description ?? "")
                                        .font(AppFonts.caption())
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                .padding(AppSpacing.cardInnerPadding)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .warmCard(cornerRadius: AppRadius.lg)
                            }
                        }
                    }

                    if let encouragement = ar.encouragement {
                        VStack(spacing: AppSpacing.xl) {
                            Divider()
                            Text(encouragement)
                                .font(.system(size: 19, weight: .medium, design: .serif))
                                .foregroundColor(AppColors.primary)
                                .multilineTextAlignment(.center)
                                .padding()
                        }
                    }
                } else if isGeneratingAI {
                    aiLoadingSection
                }

                overviewCard(report)

                if let dailyMoods = report.dailyMoods, !dailyMoods.isEmpty {
                    moodCurveCard(dailyMoods)
                }

                if let insight = report.aiInsight, !insight.isEmpty {
                    aiSectionCard(
                        icon: "lightbulb.fill",
                        title: "AI洞察",
                        content: insight
                    )
                }

                if let encouragement = report.aiEncouragement, !encouragement.isEmpty {
                    aiSectionCard(
                        icon: "sparkles",
                        title: "温暖鼓励",
                        content: encouragement,
                        highlight: true
                    )
                }

                if let suggestion = report.aiSuggestion, !suggestion.isEmpty {
                    aiSectionCard(
                        icon: "hand.raised.fill",
                        title: "下周小建议",
                        content: suggestion
                    )
                }

                shareButton

                Spacer().frame(height: 30)
            }
            .padding(AppSpacing.pageMargin)
        }
        .task {
            isGeneratingAI = true
            aiReport = await AiService.shared.generateReport(
                type: "weekly",
                startDate: report.weekStart,
                endDate: report.weekEnd
            )
            isGeneratingAI = false
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    AppColors.primary.opacity(0.05),
                    AppColors.background
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    // MARK: - Header Section
    private func headerSection(_ report: WeeklyReport) -> some View {
        VStack(spacing: 4) {
            Text(report.weekRangeText)
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
    }

    // MARK: - AI Loading Section
    private var aiLoadingSection: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer().frame(height: 8)

            // 动画指示器
            VStack(spacing: AppSpacing.lg) {
                ZStack {
                    Circle()
                        .stroke(AppColors.accentPurple.opacity(0.12), lineWidth: 3)
                        .frame(width: 48, height: 48)

                    Circle()
                        .trim(from: 0, to: 0.75)
                        .stroke(
                            LinearGradient(
                                colors: [AppColors.accentPurple, AppColors.primaryLight],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 48, height: 48)
                        .rotationEffect(.degrees(isGeneratingAI ? 360 : 0))
                        .animation(
                            .linear(duration: 1.5).repeatForever(autoreverses: false),
                            value: isGeneratingAI
                        )
                }

                VStack(spacing: 6) {
                    Text("AI 正在分析你的心情")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)

                    Text("正在生成本周洞察、总结与鼓励…")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(AppColors.textLight)
                }
            }
            .padding(.vertical, AppSpacing.xxxl)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.accentPurple.opacity(0.03))
            )

            // 骨架占位卡片
            skeletonCard
            skeletonCard
        }
    }

    private var skeletonCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            RoundedRectangle(cornerRadius: 4)
                .fill(AppColors.textLight.opacity(0.12))
                .frame(width: 120, height: 14)

            RoundedRectangle(cornerRadius: 4)
                .fill(AppColors.textLight.opacity(0.08))
                .frame(height: 12)

            RoundedRectangle(cornerRadius: 4)
                .fill(AppColors.textLight.opacity(0.08))
                .frame(height: 12)

            RoundedRectangle(cornerRadius: 4)
                .fill(AppColors.textLight.opacity(0.08))
                .frame(width: 200, height: 12)
        }
        .padding(AppSpacing.cardInnerPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    // MARK: - Overview Card
    private func overviewCard(_ report: WeeklyReport) -> some View {
        VStack(spacing: 18) {
            HStack(spacing: 6) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.primary)
                Text("本周心情概览")
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)
            }

            HStack(spacing: 48) {
                VStack(spacing: 10) {
                    Text("平均心情分")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)

                    Text(report.avgMood?.formatted1 ?? "-")
                        .font(AppFonts.number())
                        .foregroundColor(AppColors.primary)

                    if report.trendDiff != 0 {
                        HStack(spacing: 2) {
                            Text(report.trendIcon)
                            Text(String(format: "%.1f", abs(report.trendDiff)))
                        }
                        .font(AppFonts.small())
                        .foregroundColor(report.trendDiff > 0 ? AppColors.moodCalmDeep : AppColors.moodSadDeep)
                    }
                }

                VStack(spacing: 10) {
                    Text("记录次数")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)

                    Text("\(report.recordCount ?? 0)")
                        .font(AppFonts.number())
                        .foregroundColor(AppColors.primaryLight)

                    Text("次")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .frame(maxWidth: .infinity)
        .warmCard()
    }

    // MARK: - Mood Curve Card
    private func moodCurveCard(_ dailyMoods: [DailyMood]) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 6) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.primary)
                Text("心情曲线")
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)
            }

            MoodLineChart(dailyMoods: dailyMoods)
                .frame(height: 160)
        }
        .padding(AppSpacing.cardInnerPadding)
        .frame(maxWidth: .infinity)
        .warmCard()
    }

    // MARK: - AI Section Card
    private func aiSectionCard(icon: String, title: String, content: String, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(AppColors.primary)
                Text(title)
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)
            }

            Text(content)
                .font(AppFonts.bodyRounded())
                .foregroundColor(AppColors.textPrimary)
                .lineSpacing(6)
        }
        .padding(AppSpacing.cardInnerPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(highlight ? AppColors.primary.opacity(0.08) : AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        .shadow(color: AppShadow.low.color, radius: AppShadow.low.radius, x: 0, y: AppShadow.low.y)
    }

    // MARK: - Share Button
    private var shareButton: some View {
        Button(action: {}) {
            HStack(spacing: 8) {
                Image(systemName: "square.and.arrow.up")
                Text("分享周报")
            }
            .font(AppFonts.subtitle())
            .foregroundColor(AppColors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AppColors.primary.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
        }
    }
}

// MARK: - Mood Line Chart
struct MoodLineChart: View {
    let dailyMoods: [DailyMood]

    private let weekdays = ["一", "二", "三", "四", "五", "六", "日"]

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let stepX = width / CGFloat(max(dailyMoods.count - 1, 1))
            let stepY = height / 4.0

            ZStack {
                // Grid lines
                ForEach(1..<5) { i in
                    Path { path in
                        let y = height - CGFloat(i) * stepY
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: width, y: y))
                    }
                    .stroke(AppColors.divider, lineWidth: 0.5)
                }

                // Line path
                Path { path in
                    for (index, daily) in dailyMoods.enumerated() {
                        let x = CGFloat(index) * stepX
                        let y = height - CGFloat(daily.avgMood - 1) * stepY

                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(AppColors.primary, lineWidth: 2.5)

                // Data points
                ForEach(Array(dailyMoods.enumerated()), id: \.offset) { index, daily in
                    let x = CGFloat(index) * stepX
                    let y = height - CGFloat(daily.avgMood - 1) * stepY

                    Circle()
                        .fill(AppColors.primary)
                        .frame(width: 10, height: 10)
                        .position(x: x, y: y)
                }

                // X-axis labels
                HStack {
                    ForEach(Array(dailyMoods.enumerated()), id: \.offset) { index, _ in
                        Text(weekdays[safe: index] ?? "")
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .position(x: width / 2, y: height + 18)
            }
        }
    }
}

#Preview {
    NavigationView {
        ReportDetailView(reportId: 1)
    }
}
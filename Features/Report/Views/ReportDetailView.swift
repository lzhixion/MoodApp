//
//  ReportDetailView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct ReportDetailView: View {
    let reportId: Int
    @StateObject private var viewModel = ReportViewModel()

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
            VStack(spacing: 20) {
                // 标题
                headerSection(report)

                // 概览卡片
                overviewCard(report)

                // 心情曲线
                if let dailyMoods = report.dailyMoods, !dailyMoods.isEmpty {
                    moodCurveCard(dailyMoods)
                }

                // AI洞察
                if let insight = report.aiInsight, !insight.isEmpty {
                    aiCard(icon: "💡", title: "AI洞察", content: insight)
                }

                // 温暖鼓励
                if let encouragement = report.aiEncouragement, !encouragement.isEmpty {
                    aiCard(icon: "🌟", title: "温暖鼓励", content: encouragement, highlight: true)
                }

                // 下周建议
                if let suggestion = report.aiSuggestion, !suggestion.isEmpty {
                    aiCard(icon: "💪", title: "下周小建议", content: suggestion)
                }

                // 分享按钮
                shareButton

                Spacer().frame(height: 30)
            }
            .padding(AppSpacing.pageMargin)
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

    // MARK: - Overview Card
    private func overviewCard(_ report: WeeklyReport) -> some View {
        VStack(spacing: 16) {
            Text("📊 本周心情概览")
                .font(AppFonts.body())
                .fontWeight(.medium)
                .foregroundColor(AppColors.textPrimary)

            HStack(spacing: 40) {
                // 平均心情分
                VStack(spacing: 8) {
                    Text("平均心情分")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)

                    Text(report.avgMood?.formatted1 ?? "-")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(AppColors.primary)

                    if report.trendDiff != 0 {
                        HStack(spacing: 2) {
                            Text(report.trendIcon)
                            Text(String(format: "%.1f", abs(report.trendDiff)))
                        }
                        .font(AppFonts.caption())
                        .foregroundColor(report.trendDiff > 0 ? AppColors.moodCalm : AppColors.moodSad)
                    }
                }

                // 记录次数
                VStack(spacing: 8) {
                    Text("记录次数")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)

                    Text("\(report.recordCount ?? 0)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(AppColors.secondary)

                    Text("次")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - Mood Curve Card
    private func moodCurveCard(_ dailyMoods: [DailyMood]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("📈 心情曲线")
                .font(AppFonts.body())
                .fontWeight(.medium)
                .foregroundColor(AppColors.textPrimary)

            MoodLineChart(dailyMoods: dailyMoods)
                .frame(height: 150)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - AI Card
    private func aiCard(icon: String, title: String, content: String, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(AppFonts.body())
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.textPrimary)
            }

            Text(content)
                .font(AppFonts.body())
                .foregroundColor(AppColors.textPrimary)
                .lineSpacing(6)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(highlight ? AppColors.primary.opacity(0.1) : Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - Share Button
    private var shareButton: some View {
        Button(action: {
            // 分享功能
        }) {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("分享周报")
            }
            .font(AppFonts.body())
            .foregroundColor(AppColors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(AppColors.primary.opacity(0.1))
            .cornerRadius(12)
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
            let stepY = height / 4.0 // 1-5分，4个间隔

            ZStack {
                // 网格线
                ForEach(1..<5) { i in
                    Path { path in
                        let y = height - CGFloat(i) * stepY
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: width, y: y))
                    }
                    .stroke(AppColors.divider, lineWidth: 0.5)
                }

                // 曲线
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
                .stroke(AppColors.primary, lineWidth: 2)

                // 数据点
                ForEach(Array(dailyMoods.enumerated()), id: \.offset) { index, daily in
                    let x = CGFloat(index) * stepX
                    let y = height - CGFloat(daily.avgMood - 1) * stepY

                    Circle()
                        .fill(AppColors.primary)
                        .frame(width: 8, height: 8)
                        .position(x: x, y: y)
                }

                // X轴标签
                HStack {
                    ForEach(Array(dailyMoods.enumerated()), id: \.offset) { index, _ in
                        Text(weekdays[safe: index] ?? "")
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .position(x: width / 2, y: height + 15)
            }
        }
    }
}

#Preview {
    NavigationView {
        ReportDetailView(reportId: 1)
    }
}

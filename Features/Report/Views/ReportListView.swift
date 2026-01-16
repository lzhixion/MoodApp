//
//  ReportListView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct ReportListView: View {
    @StateObject private var viewModel = ReportViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView()
            } else if viewModel.reports.isEmpty {
                EmptyStateView(
                    icon: "📊",
                    title: "还没有周报",
                    message: "坚持记录一周后生成第一份周报"
                )
            } else {
                reportList
            }
        }
        .navigationTitle("AI周报")
        .task {
            await viewModel.loadReports()
        }
    }

    private var reportList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.reports) { report in
                    NavigationLink(destination: ReportDetailView(reportId: report.id)) {
                        ReportCard(report: report)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(AppSpacing.pageMargin)
        }
    }
}

// MARK: - Report Card
struct ReportCard: View {
    let report: WeeklyReport

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📋")
                    .font(.system(size: 24))

                Text(report.weekRangeText)
                    .font(AppFonts.body())
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppColors.textLight)
            }

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("平均心情")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textSecondary)

                    HStack(spacing: 4) {
                        Text(report.avgMood?.formatted1 ?? "-")
                            .font(AppFonts.title())
                            .foregroundColor(AppColors.textPrimary)

                        if report.trendDiff != 0 {
                            Text("\(report.trendIcon)\(abs(report.trendDiff).formatted1)")
                                .font(AppFonts.caption())
                                .foregroundColor(report.trendDiff > 0 ? AppColors.moodCalm : AppColors.moodSad)
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("记录次数")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textSecondary)

                    Text("\(report.recordCount ?? 0) 次")
                        .font(AppFonts.title())
                        .foregroundColor(AppColors.textPrimary)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    NavigationStack {
        ReportListView()
    }
}

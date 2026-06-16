//
//  ReportListView.swift
//  MoodApp
//
//  Updated - 呼吸感 + 设计 token 统一
//

import SwiftUI

struct ReportListView: View {
    @StateObject private var viewModel = ReportViewModel()
    @State private var showError: Bool = false

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.reports.isEmpty {
                LoadingView()
            } else if viewModel.reports.isEmpty {
                EmptyStateView(
                    icon: "doc.text.magnifyingglass",
                    title: "还没有周报",
                    message: "坚持记录一周后生成第一份周报"
                )
            } else {
                reportList
            }
        }
        .navigationTitle("AI周报")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task { await viewModel.generateReport() }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.primary)
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
        .task {
            await viewModel.loadReports()
        }
        .onChange(of: viewModel.errorMessage) { newValue in
            showError = newValue != nil
        }
        .alert("提示", isPresented: $showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var reportList: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.lg) {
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
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppColors.primary)
                    .frame(width: 36, height: 36)
                    .background(AppColors.primary.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))

                Text(report.weekRangeText)
                    .font(AppFonts.subtitle())
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppColors.textLight)
            }

            Divider()
                .foregroundColor(AppColors.divider)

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
                                .font(AppFonts.small())
                                .foregroundColor(report.trendDiff > 0 ? AppColors.moodCalmDeep : AppColors.moodSadDeep)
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
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.lg)
    }
}

#Preview {
    NavigationStack {
        ReportListView()
    }
}
//
//  CalendarView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()

    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 月份选择器
                monthSelector

                // 星期标题
                weekdayHeader

                // 日历网格
                calendarGrid

                // 图例
                legendView

                // 底部占位空间，确保内容不被TabBar遮挡
                Spacer()
                    .frame(height: 100)
            }
            .background(AppColors.background)
            .navigationBarHidden(true)
            .task {
                await viewModel.loadCalendarData()
            }
            .sheet(isPresented: $viewModel.showDayDetail) {
                if let detail = viewModel.selectedDayDetail {
                    DayDetailSheet(detail: detail)
                        .presentationDetents([.medium, .large])
                }
            }
        }
    }

    // MARK: - Month Selector
    private var monthSelector: some View {
        HStack {
            Button(action: viewModel.previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundColor(AppColors.textPrimary)
            }

            Spacer()

            Text(viewModel.monthYearText)
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            Spacer()

            Button(action: viewModel.nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.vertical, 16)
    }

    // MARK: - Weekday Header
    private var weekdayHeader: some View {
        HStack {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.bottom, 8)
    }

    // MARK: - Calendar Grid
    private var calendarGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(viewModel.daysInMonth.enumerated()), id: \.offset) { index, date in
                if let date = date {
                    CalendarDayCell(
                        date: date,
                        calendarDay: viewModel.calendarDay(for: date),
                        isToday: viewModel.isToday(date)
                    ) {
                        Task {
                            await viewModel.selectDay(date)
                        }
                    }
                } else {
                    Color.clear
                        .frame(height: 50)
                }
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
    }

    // MARK: - Legend View
    private var legendView: some View {
        VStack(spacing: 8) {
            Divider()
                .padding(.vertical, 8)

            HStack(spacing: 16) {
                legendItem(color: AppColors.moodHappy, text: "开心")
                legendItem(color: AppColors.moodCalm, text: "平静")
                legendItem(color: AppColors.moodNeutral, text: "一般")
                legendItem(color: AppColors.moodLow, text: "低落")
                legendItem(color: AppColors.moodSad, text: "难过")
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.top, 16)
    }

    private func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(AppFonts.small())
                .foregroundColor(AppColors.textSecondary)
        }
    }
}

// MARK: - Calendar Day Cell
struct CalendarDayCell: View {
    let date: Date
    let calendarDay: CalendarDay?
    let isToday: Bool
    let action: () -> Void

    private var dayNumber: Int {
        Calendar.current.component(.day, from: date)
    }

    private var moodColor: Color? {
        guard let mood = calendarDay?.mainMood else { return nil }
        return AppColors.moodColor(for: mood)
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(dayNumber)")
                    .font(AppFonts.body())
                    .foregroundColor(isToday ? .white : AppColors.textPrimary)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(isToday ? AppColors.primary : Color.clear)
                    )

                // 心情指示点
                if let color = moodColor {
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 8, height: 8)
                }
            }
            .frame(height: 50)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Day Detail Sheet
struct DayDetailSheet: View {
    let detail: DayDetail

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if detail.records.isEmpty {
                        // 空状态
                        EmptyStateView(
                            icon: "📝",
                            title: "暂无记录",
                            message: "这一天还没有记录心情"
                        )
                    } else {
                        // 记录列表
                        ForEach(detail.records) { record in
                            DayRecordCard(record: record)
                        }

                        // 当日均值
                        if let avgMood = detail.avgMood {
                            HStack {
                                Spacer()
                                Text("今日心情均值：\(avgMood.formatted1) 分")
                                    .font(AppFonts.caption())
                                    .foregroundColor(AppColors.textSecondary)
                                Spacer()
                            }
                            .padding(.top, 8)
                        }
                    }
                }
                .padding(AppSpacing.pageMargin)
            }
            .navigationTitle(formatDate(detail.date))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func formatDate(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            return date.formatted("M月d日 EEEE")
        }
        return dateString
    }
}

// MARK: - Day Record Card
struct DayRecordCard: View {
    let record: MoodRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(record.formattedTime)
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                HStack(spacing: 4) {
                    Text(record.moodType.emoji)
                        .font(.system(size: 20))
                    Text(record.moodType.name)
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.textPrimary)
                }
            }

            // 标签使用FlowLayout自动换行
            if let tags = record.tags, !tags.isEmpty {
                if #available(iOS 16.0, *) {
                    FlowLayout(spacing: 8) {
                        ForEach(tags, id: \.self) { tag in
                            Text(tag)
                                .font(AppFonts.caption())
                                .foregroundColor(AppColors.textSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppColors.divider.opacity(0.3))
                                .cornerRadius(6)
                        }
                    }
                } else {
                    // iOS 15 fallback - 使用单行文本
                    Text(tags.joined(separator: "、"))
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(2)
                }
            }

            // 备注支持多行显示
            if let note = record.note, !note.isEmpty {
                Text(note)
                    .font(AppFonts.body())
                    .foregroundColor(AppColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    CalendarView()
}

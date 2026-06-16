//
//  CalendarView.swift
//  MoodApp
//
//  Updated - 呼吸感优化
//

import SwiftUI

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()

    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 月份选择器
                monthSelector

                // 星期标题
                weekdayHeader

                // 日历网格
                calendarGrid

                // 底部趋势线
                trendLineView

                // 图例
                legendView

                Spacer()
                    .frame(height: 100)
            }
        }
        .background(AppColors.background)
        .navigationBarHidden(true)
        .task {
            await viewModel.loadCalendarData()
        }
        .refreshable {
            await viewModel.loadCalendarData()
        }
        .sheet(isPresented: $viewModel.showDayDetail) {
            if let detail = viewModel.selectedDayDetail {
                DayDetailSheet(detail: detail)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Month Selector
    private var monthSelector: some View {
        HStack {
            Button(action: viewModel.previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.primary)
                    .frame(width: 40, height: 40)
            }

            Spacer()

            VStack(spacing: 4) {
                Text(viewModel.monthYearText)
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
            }

            Spacer()

            Button(action: viewModel.nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.primary)
                    .frame(width: 40, height: 40)
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.vertical, 20)
    }

    // MARK: - Weekday Header
    private var weekdayHeader: some View {
        HStack {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(AppFonts.caption())
                    .foregroundColor(
                        day == "六" || day == "日"
                            ? AppColors.primaryLight
                            : AppColors.textSecondary
                    )
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.bottom, 10)
    }

    // MARK: - Calendar Grid
    private var calendarGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(viewModel.daysInMonth.enumerated()), id: \.offset) { index, date in
                if let date = date {
                    let calDay = viewModel.calendarDay(for: date)
                    let today = viewModel.isToday(date)
                    CalendarDayCell(
                        date: date,
                        calendarDay: calDay,
                        isToday: today
                    ) {
                        Task {
                            await viewModel.selectDay(date)
                        }
                    }
                } else {
                    Color.clear
                        .frame(height: 56)
                }
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
    }

    // MARK: - Trend Line View
    private var trendLineView: some View {
        VStack(spacing: 10) {
            Divider()
                .foregroundColor(AppColors.divider)
                .padding(.vertical, 12)

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.primary)
                    Text("近日心情")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)
                }

                HStack(spacing: 0) {
                    ForEach(Array(viewModel.recentSevenDays.enumerated()), id: \.offset) { index, day in
                        if let moodInt = day.mainMood,
                           let mood = MoodType(rawValue: moodInt) {
                            Text(mood.emoji)
                                .font(.system(size: 20))
                                .frame(width: 36, alignment: .center)
                        } else {
                            Circle()
                                .fill(AppColors.textLight.opacity(0.2))
                                .frame(width: 8, height: 8)
                                .frame(width: 36, alignment: .center)
                        }
                    }
                }

                HStack(spacing: 0) {
                    ForEach(Array(viewModel.recentSevenDays.enumerated()), id: \.offset) { index, day in
                        Text(formatDayNumber(day.date))
                            .font(AppFonts.tiny())
                            .foregroundColor(AppColors.textLight)
                            .frame(width: 36, alignment: .center)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.pageMargin)
        }
        .padding(.top, 12)
    }

    private func formatDayNumber(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            return String(Calendar.current.component(.day, from: date))
        }
        return ""
    }

    // MARK: - Legend
    private var legendView: some View {
        HStack(spacing: 12) {
            ForEach(MoodType.allCases, id: \.self) { mood in
                HStack(spacing: 5) {
                    Circle()
                        .fill(AppColors.moodColor(for: mood.rawValue))
                        .frame(width: 10, height: 10)
                    Text(mood.name)
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .padding(.top, 24)
        .frame(maxWidth: .infinity)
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

    private var moodScore: Int? {
        calendarDay?.mainMood
    }

    private var recordCount: Int {
        calendarDay?.recordCount ?? 0
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                // Today highlight
                if isToday {
                    Circle()
                        .fill(AppColors.primary.opacity(0.12))
                        .frame(width: 42, height: 42)
                }

                // Mood color circle
                if let score = moodScore {
                    Circle()
                        .fill(AppColors.moodColor(for: score).opacity(0.55))
                        .frame(width: 38, height: 38)
                }

                // Day number
                Text("\(dayNumber)")
                    .font(.system(
                        size: 15,
                        weight: isToday ? .bold : .regular,
                        design: .rounded
                    ))
                    .foregroundColor(
                        moodScore != nil
                            ? .white
                            : (isToday ? AppColors.primary : AppColors.textPrimary)
                    )

                // Multi-record indicator
                if recordCount > 1 {
                    VStack {
                        Spacer()
                        HStack(spacing: 2) {
                            ForEach(0..<min(recordCount, 3), id: \.self) { _ in
                                Circle()
                                    .fill(Color.white.opacity(0.9))
                                    .frame(width: 3, height: 3)
                            }
                        }
                        .padding(.bottom, 3)
                    }
                }
            }
            .frame(height: 56)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDayLabel)
        .accessibilityHint("双击查看当天详情")
    }

    private var accessibilityDayLabel: String {
        var label = "\(dayNumber)日"
        if let score = moodScore, let type = MoodType(rawValue: score) {
            label += "，心情\(type.name)"
        } else {
            label += "，无记录"
        }
        if isToday { label += "，今天" }
        return label
    }
}

// MARK: - Day Detail Sheet
struct DayDetailSheet: View {
    @State private var detail: DayDetail
    @State private var recordToDelete: MoodRecord?
    @State private var showDeleteAlert = false

    init(detail: DayDetail) {
        _detail = State(initialValue: detail)
    }

    private var moodStats: [MoodType: Int] {
        var stats: [MoodType: Int] = [:]
        for record in detail.records {
            stats[record.moodType, default: 0] += 1
        }
        return stats
    }

    private var avgMoodEmoji: String {
        guard let avg = detail.avgMood else { return "😐" }
        switch avg {
        case 4.5...5.0: return "😄"
        case 3.5..<4.5: return "😊"
        case 2.5..<3.5: return "😐"
        case 1.5..<2.5: return "😔"
        default: return "😢"
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if !detail.records.isEmpty {
                    summaryHeader
                    Divider().foregroundColor(AppColors.divider)
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        if detail.records.isEmpty {
                            EmptyStateView(
                                icon: "calendar.badge.plus",
                                title: "暂无记录",
                                message: "这一天还没有心情记录"
                            )
                            .padding(.top, 60)
                        } else {
                            ForEach(detail.records) { record in
                                DayRecordCell(record: record)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            recordToDelete = record
                                            showDeleteAlert = true
                                        } label: {
                                            Label("删除", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)
                    .padding(.vertical, AppSpacing.lg)
                }
            }
            .background(AppColors.background)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .alert("确认删除", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) {
                    recordToDelete = nil
                }
                Button("删除", role: .destructive) {
                    if let record = recordToDelete {
                        Task { await deleteRecord(record) }
                    }
                }
            } message: {
                Text("删除后将无法恢复，确定要删除这条记录吗？")
            }
        }
    }

    // MARK: - Summary Header
    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(formatDateWithWeekday(detail.date))
                .font(AppFonts.headline())
                .foregroundColor(AppColors.textPrimary)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.primary)
                    Text("今日情绪")
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textPrimary)
                }

                let sorted = moodStats.sorted { $0.value > $1.value }
                HStack(spacing: 8) {
                    ForEach(Array(sorted.enumerated()), id: \.offset) { idx, item in
                        HStack(spacing: 4) {
                            Circle()
                                .fill(AppColors.moodColor(for: item.key.rawValue))
                                .frame(width: 8, height: 8)
                            Text("\(item.key.name) \(item.value)次")
                                .font(AppFonts.small())
                                .foregroundColor(AppColors.textSecondary)
                        }
                        if idx < sorted.count - 1 {
                            Text("·")
                                .foregroundColor(AppColors.textLight)
                                .font(AppFonts.small())
                        }
                    }
                }

                if let avg = detail.avgMood {
                    HStack(spacing: 4) {
                        Text(avgMoodEmoji)
                            .font(.system(size: 18))
                        Text(String(format: "平均心情 %.1f", avg))
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.vertical, AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
    }

    // MARK: - Helpers
    private func formatDateWithWeekday(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "M月d日 EEEE"
            return formatter.string(from: date)
        }
        return dateString
    }

    private func deleteRecord(_ record: MoodRecord) async {
        do {
            let _: APIResponse<String> = try await NetworkManager.shared.request(
                endpoint: .deleteMood(record.id)
            )
            // 从本地状态移除已删除的记录
            var updatedRecords = detail.records
            updatedRecords.removeAll { $0.id == record.id }
            // 重新计算平均心情
            let remainingMoods = updatedRecords.map(\.mood)
            let newAvg = remainingMoods.isEmpty ? nil : Double(remainingMoods.reduce(0, +)) / Double(remainingMoods.count)
            detail = DayDetail(date: detail.date, avgMood: newAvg, records: updatedRecords)
            ToastManager.shared.success("删除成功")
            recordToDelete = nil
        } catch {
            ToastManager.shared.error("删除失败")
        }
    }
}

// MARK: - Day Record Cell
struct DayRecordCell: View {
    let record: MoodRecord
    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(record.formattedTime)
                    .font(AppFonts.small())
                    .foregroundColor(AppColors.textLight)

                HStack(spacing: 8) {
                    Circle()
                        .fill(AppColors.moodGradient(for: record.mood).first ?? AppColors.moodNeutral)
                        .frame(width: 10, height: 10)

                    Text(record.moodType.emoji)
                        .font(.system(size: 20))

                    Text(record.moodType.name)
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.textPrimary)
                }

                if let tags = record.tags, !tags.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            Text(tag)
                                .font(AppFonts.tiny())
                                .foregroundColor(AppColors.primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(AppColors.primary.opacity(0.1))
                                .cornerRadius(6)
                        }
                    }
                }

                if let note = record.note, !note.isEmpty {
                    Text(note)
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(2)
                }
            }
            .padding(AppSpacing.cardInnerPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.cardBackground)
            .cornerRadius(AppRadius.md)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            MoodDetailView(record: record)
        }
    }
}

// MARK: - Preview
#Preview {
    CalendarView()
}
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
        ScrollView {
            VStack(spacing: 0) {
                // 月份选择器（不含图例）
                monthSelector

                // 星期标题
                weekdayHeader

                // 日历网格
                calendarGrid

                // 底部趋势线
                trendLineView

                // 图例（趋势线下方，居中）
                legendView

                // 底部占位空间，确保内容不被TabBar遮挡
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

    // MARK: - Month Selector（简化版，不含图例）
    private var monthSelector: some View {
        HStack {
            Button(action: viewModel.previousMonth) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#FF7F50"))
            }

            Spacer()

            Text(formatChineseMonth(viewModel.monthYearText))
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#333333"))

            Spacer()

            Button(action: viewModel.nextMonth) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#FF7F50"))
            }
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.vertical, 16)
    }

    // 格式化为中文月份："2026年1月"
    private func formatChineseMonth(_ monthYearText: String) -> String {
        // monthYearText 格式: "2026年1月"
        return monthYearText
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

    // MARK: - Trend Line View（底部趋势线）
    private var trendLineView: some View {
        VStack(spacing: 12) {
            Divider()
                .padding(.vertical, 8)

            VStack(alignment: .leading, spacing: 10) {
                // Emoji序列行
                HStack(spacing: 0) {
                    // 图标
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#FF7F50"))
                        .frame(width: 30, alignment: .leading)  // 固定图标区域宽度

                    // Emoji序列（每个emoji居中对齐）
                    ForEach(Array(viewModel.recentSevenDays.enumerated()), id: \.offset) { index, day in
                        if let moodInt = day.mainMood,
                           let mood = MoodType(rawValue: moodInt) {
                            Text(moodEmoji(for: mood))
                                .font(.system(size: 16))
                                .frame(width: 28, alignment: .center)  // 固定宽度，居中
                        } else {
                            Text("⚪")
                                .font(.system(size: 16))
                                .opacity(0.3)
                                .frame(width: 28, alignment: .center)  // 固定宽度，居中
                        }
                    }
                }

                // 日期标注行（与emoji精确对齐）
                HStack(spacing: 0) {
                    // 占位，与图标宽度一致
                    Spacer()
                        .frame(width: 30)

                    // 日期序列（每个日期居中对齐）
                    ForEach(Array(viewModel.recentSevenDays.enumerated()), id: \.offset) { index, day in
                        Text(formatDayNumber(day.date))
                            .font(.system(size: 11))
                            .foregroundColor(AppColors.textSecondary)
                            .frame(width: 28, alignment: .center)  // 与emoji宽度一致，居中
                    }
                }
            }
            .padding(.horizontal, AppSpacing.pageMargin)
        }
        .padding(.top, 8)
    }

    // MARK: - Legend View（图例，居中）
    private var legendView: some View {
        VStack(spacing: 12) {
            // 居中的emoji图例
            HStack(spacing: 8) {
                Text("🟡 开心")
                    .font(.system(size: 11))
                Text("｜")
                    .foregroundColor(AppColors.textSecondary.opacity(0.5))
                    .font(.system(size: 11))
                Text("🟢 平静")
                    .font(.system(size: 11))
                Text("｜")
                    .foregroundColor(AppColors.textSecondary.opacity(0.5))
                    .font(.system(size: 11))
                Text("⚪ 一般")
                    .font(.system(size: 11))
                Text("｜")
                    .foregroundColor(AppColors.textSecondary.opacity(0.5))
                    .font(.system(size: 11))
                Text("🟣 低落")
                    .font(.system(size: 11))
                Text("｜")
                    .foregroundColor(AppColors.textSecondary.opacity(0.5))
                    .font(.system(size: 11))
                Text("🔵 难过")
                    .font(.system(size: 11))
            }
            .foregroundColor(AppColors.textSecondary)
        }
        .padding(.top, 24)  // 增加上边距，与趋势线拉开距离
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)  // 居中
    }

    // 情绪emoji映射
    private func moodEmoji(for mood: MoodType) -> String {
        switch mood {
        case .happy: return "🟡"
        case .calm: return "🟢"
        case .neutral: return "⚪"
        case .low: return "🟣"
        case .sad: return "🔵"
        }
    }

    // 格式化日期为数字（如 "2026-01-17" → "17"）
    private func formatDayNumber(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            return String(Calendar.current.component(.day, from: date))
        }
        return ""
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

    // 情绪emoji（使用新的emoji色块）
    private var moodEmoji: String? {
        guard let moodInt = calendarDay?.mainMood,
              let mood = MoodType(rawValue: moodInt) else { return nil }
        switch mood {
        case .happy: return "🟡"
        case .calm: return "🟢"
        case .neutral: return "⚪"
        case .low: return "🟣"
        case .sad: return "🔵"
        }
    }

    // 记录数量
    private var recordCount: Int {
        calendarDay?.recordCount ?? 0
    }

    // 是否有记录
    private var hasRecords: Bool {
        recordCount > 0
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                // 主体：日期数字 + 情绪emoji（右下角）
                ZStack(alignment: .bottomTrailing) {
                    // 日期数字
                    Text("\(dayNumber)")
                        .font(.system(size: 16, weight: isToday ? .bold : .regular))
                        .foregroundColor(isToday ? .white : Color(hex: "#333333"))
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(isToday ? Color(hex: "#FF7F50") : Color.clear)
                        )

                    // 情绪emoji（右下角，避免与日期重叠）
                    if let emoji = moodEmoji {
                        HStack(spacing: 2) {
                            Text(emoji)
                                .font(.system(size: 14))

                            // 多条记录数字（可选）
                            if recordCount > 1 {
                                Text("\(recordCount)")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(2)
                                    .background(Circle().fill(Color(hex: "#FF7F50")))
                            }
                        }
                        .offset(x: 12, y: 12)
                    }
                }
                .frame(height: 50)

                // 今日状态提示（右上角，浅绿色）
                if isToday && hasRecords {
                    Text("✅")
                        .font(.system(size: 8))
                        .opacity(0.7)
                        .offset(x: 2, y: -2)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Day Detail Sheet
struct DayDetailSheet: View {
    let detail: DayDetail
    @State private var recordToDelete: MoodRecord?
    @State private var showDeleteAlert = false

    // 计算情绪统计
    private var moodStats: [MoodType: Int] {
        var stats: [MoodType: Int] = [:]
        for record in detail.records {
            stats[record.moodType, default: 0] += 1
        }
        return stats
    }

    // 计算平均情绪emoji
    private var avgMoodEmoji: String {
        guard let avgMood = detail.avgMood else { return "😐" }
        switch avgMood {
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
                // 顶部统计区域
                if !detail.records.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        // 日期显示
                        Text(formatDateWithWeekday(detail.date))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)

                        // 概览栏
                        VStack(alignment: .leading, spacing: 12) {
                            // 今日情绪标题
                            HStack(spacing: 6) {
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "#FF7F50"))
                                Text("今日情绪：")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(AppColors.textPrimary)
                            }

                            // 情绪统计列表（换行显示）
                            let sortedMoods = moodStats.sorted(by: { $0.value > $1.value })
                            HStack(spacing: 4) {
                                ForEach(Array(sortedMoods.enumerated()), id: \.offset) { index, item in
                                    HStack(spacing: 4) {
                                        Text(item.key.emoji)
                                            .font(.system(size: 16))
                                        Text("\(item.key.name) ×\(item.value)")
                                            .font(.system(size: 14))
                                            .foregroundColor(AppColors.textPrimary)
                                    }

                                    if index < sortedMoods.count - 1 {
                                        Text("｜")
                                            .font(.system(size: 14))
                                            .foregroundColor(AppColors.textSecondary.opacity(0.5))
                                    }
                                }
                            }
                            .padding(.leading, 20)

                            // 平均情绪 - 单独一行
                            if let avgMood = detail.avgMood {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 13))
                                        .foregroundColor(Color(hex: "#FF7F50"))
                                    Text("平均情绪：")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppColors.textSecondary)
                                    Text(avgMoodEmoji)
                                        .font(.system(size: 20))
                                }
                                .padding(.leading, 20)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                    .background(Color.white)

                    Divider()
                }

                // 记录列表
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if detail.records.isEmpty {
                            // 空状态
                            EmptyStateView(
                                icon: "📝",
                                title: "暂无记录",
                                message: "这一天还没有记录心情"
                            )
                            .padding(.top, 60)
                        } else {
                            // 记录列表
                            ForEach(detail.records) { record in
                                ImprovedDayRecordCard(record: record)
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
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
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
                        Task {
                            await deleteRecord(record)
                        }
                    }
                }
            } message: {
                Text("删除后将无法恢复，确定要删除这条记录吗？")
            }
        }
    }

    private func formatDateWithWeekday(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "M月d日 EEEE"
            return formatter.string(from: date)
        }
        return dateString
    }

    private func formatDate(_ dateString: String) -> String {
        if let date = dateString.toDate() {
            return date.formatted("M月d日 EEEE")
        }
        return dateString
    }

    private func deleteRecord(_ record: MoodRecord) async {
        do {
            let _: APIResponse<String> = try await NetworkManager.shared.request(
                endpoint: .deleteMood(record.id)
            )
            ToastManager.shared.success("删除成功")
            recordToDelete = nil
        } catch {
            ToastManager.shared.error("删除失败")
        }
    }
}

// MARK: - Improved Day Record Card
struct ImprovedDayRecordCard: View {
    let record: MoodRecord
    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // 时间
                Text(record.formattedTime)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)

                // 情绪显示 - 使用 • 符号
                HStack(spacing: 8) {
                    Text("•")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)

                    Text(record.moodType.emoji)
                        .font(.system(size: 18))

                    Text(record.moodType.name)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)
                }

                // 标签
                if let tags = record.tags, !tags.isEmpty {
                    Text(tags.joined(separator: "｜"))
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.textSecondary)
                        .lineLimit(1)
                }

                // 备注
                if let note = record.note, !note.isEmpty {
                    Text(note)
                        .font(.system(size: 15))
                        .foregroundColor(AppColors.textPrimary)
                        .lineLimit(2)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            MoodDetailView(record: record)
        }
    }
}

// MARK: - Day Record Card
struct DayRecordCard: View {
    let record: MoodRecord
    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
        } label: {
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
                        .lineLimit(3)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            MoodDetailView(record: record)
        }
    }
}

#Preview {
    CalendarView()
}

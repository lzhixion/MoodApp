//
//  CalendarViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CalendarViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentDate: Date = Date()
    @Published var calendarDays: [CalendarDay] = []
    @Published var selectedDayDetail: DayDetail?
    @Published var showDayDetail: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Computed Properties
    var currentYear: Int {
        Calendar.current.component(.year, from: currentDate)
    }

    var currentMonth: Int {
        Calendar.current.component(.month, from: currentDate)
    }

    var monthYearText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentDate)
    }

    var daysInMonth: [Date?] {
        let calendar = Calendar.current

        // 获取当月第一天
        guard let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentDate)) else {
            return []
        }

        // 获取当月天数
        guard let range = calendar.range(of: .day, in: .month, for: currentDate) else {
            return []
        }

        // 获取第一天是星期几 (1=周日, 2=周一, ..., 7=周六)
        // 转换为 0=周日, 1=周一, ...
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth) - 1

        var days: [Date?] = []

        // 添加空位（上个月的日期）
        for _ in 0..<firstWeekday {
            days.append(nil)
        }

        // 添加当月日期
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }

        return days
    }

    // 过去7天的情绪数据（用于趋势线）
    var recentSevenDays: [CalendarDay] {
        let calendar = Calendar.current
        var days: [CalendarDay] = []

        // 获取过去7天的日期
        for i in (0..<7).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dateString = date.yearMonthDay
                // 查找是否有对应的日历数据
                if let calendarDay = calendarDays.first(where: { $0.date == dateString }) {
                    days.append(calendarDay)
                } else {
                    // 没有数据时创建空记录
                    days.append(CalendarDay(date: dateString, avgMood: nil, recordCount: 0, mainMood: nil))
                }
            }
        }

        return days
    }

    // MARK: - Private Properties
    private let moodService = MoodService.shared

    // MARK: - Methods

    func loadCalendarData() async {
        isLoading = true
        errorMessage = nil

        do {
            calendarDays = try await moodService.getCalendarData(year: currentYear, month: currentMonth)
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "加载失败"
        }

        isLoading = false
    }

    func previousMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate) {
            currentDate = newDate
            Task {
                await loadCalendarData()
            }
        }
    }

    func nextMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: 1, to: currentDate) {
            currentDate = newDate
            Task {
                await loadCalendarData()
            }
        }
    }

    func selectDay(_ date: Date) async {
        let dateString = date.yearMonthDay

        isLoading = true
        do {
            selectedDayDetail = try await moodService.getDayDetail(date: dateString)
            showDayDetail = true
        } catch {
            // 可能是当天没有记录
            selectedDayDetail = DayDetail(date: dateString, avgMood: nil, records: [])
            showDayDetail = true
        }
        isLoading = false
    }

    func calendarDay(for date: Date) -> CalendarDay? {
        let dateString = date.yearMonthDay
        return calendarDays.first { $0.date == dateString }
    }

    func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
}

//
//  AdvancedStatsChartViews.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import SwiftUI
import Charts

// MARK: - Trend Chart View
@available(iOS 16.0, *)
struct TrendChartView: View {
    let dataPoints: [TrendDataPoint]
    let period: String

    var periodText: String {
        switch period {
        case "week": return "周"
        case "month": return "月"
        case "quarter": return "季"
        case "year": return "年"
        default: return ""
        }
    }

    var avgValue: Double {
        guard !dataPoints.isEmpty else { return 0 }
        return dataPoints.map { $0.displayValue }.reduce(0, +) / Double(dataPoints.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("心情趋势 - 本\(periodText)")
                .font(.headline)
                .foregroundColor(.primary)

            if !dataPoints.isEmpty {
                Chart {
                    ForEach(dataPoints) { point in
                        // 折线
                        LineMark(
                            x: .value("日期", point.label),
                            y: .value("心情值", point.displayValue)
                        )
                        .foregroundStyle(Color.blue.gradient)
                        .interpolationMethod(.catmullRom)

                        // 渐变填充
                        AreaMark(
                            x: .value("日期", point.label),
                            yStart: .value("最小", 1.0),
                            yEnd: .value("心情值", point.displayValue)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)

                        // 数据点
                        PointMark(
                            x: .value("日期", point.label),
                            y: .value("心情值", point.displayValue)
                        )
                        .foregroundStyle(Color.blue)
                        .symbol(.circle)
                        .symbolSize(30)
                    }

                    // 平均线
                    RuleMark(y: .value("平均", avgValue))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                        .foregroundStyle(Color.gray.opacity(0.5))
                }
                .chartYScale(domain: 1...5)
                .chartYAxis {
                    AxisMarks(values: [1, 2, 3, 4, 5]) { value in
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text(moodLabel(for: intValue))
                                    .font(.caption2)
                            }
                        }
                        AxisGridLine()
                    }
                }
                .frame(height: 200)
            } else {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    private func moodLabel(for value: Int) -> String {
        switch value {
        case 1: return "难过"
        case 2: return "低落"
        case 3: return "一般"
        case 4: return "平静"
        case 5: return "开心"
        default: return ""
        }
    }
}

// MARK: - Mood Distribution Pie Chart
@available(iOS 16.0, *)
struct MoodDistributionPieChart: View {
    let distribution: [String: Int]

    private var chartData: [(mood: String, count: Int, color: Color)] {
        MoodType.allCases.compactMap { moodType in
            guard let count = distribution[String(moodType.rawValue)], count > 0 else { return nil }
            return (moodType.emoji, count, AppColors.moodColor(for: moodType.rawValue))
        }.sorted { $0.count > $1.count }
    }

    private var totalCount: Int {
        distribution.values.reduce(0, +)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("心情分布")
                .font(.headline)
                .foregroundColor(.primary)

            if !chartData.isEmpty {
                HStack(spacing: 20) {
                    // 圆环图
                    Chart(chartData, id: \.mood) { item in
                        SectorMark(
                            angle: .value("数量", item.count),
                            innerRadius: .ratio(0.5)
                        )
                        .foregroundStyle(item.color.gradient)
                        .cornerRadius(4)
                    }
                    .frame(width: 150, height: 150)

                    // 图例
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(chartData, id: \.mood) { item in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 12, height: 12)

                                Text(item.mood)
                                    .font(.caption)

                                Text("\(item.count)次")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)

                                Spacer()

                                Text(String(format: "%.1f%%", Double(item.count) * 100 / Double(totalCount)))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            } else {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Tag Stats Bar Chart
@available(iOS 16.0, *)
struct TagStatsBarChart: View {
    let tagStats: [TagStats]

    private var topTags: [TagStats] {
        Array(tagStats.prefix(10))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("标签统计")
                .font(.headline)
                .foregroundColor(.primary)

            if !topTags.isEmpty {
                Chart(topTags, id: \.tag) { item in
                    BarMark(
                        x: .value("次数", item.count),
                        y: .value("标签", item.tag)
                    )
                    .foregroundStyle(moodGradient(for: item.avgMood))
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(position: .bottom)
                }
                .frame(height: CGFloat(topTags.count * 40))
            } else {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    private func moodGradient(for avgMood: Double) -> LinearGradient {
        let color: Color
        if avgMood < 2 {
            color = .red
        } else if avgMood < 3 {
            color = .orange
        } else if avgMood < 4 {
            color = .yellow
        } else {
            color = .green
        }
        return LinearGradient(colors: [color.opacity(0.8), color], startPoint: .leading, endPoint: .trailing)
    }
}

// MARK: - Time Slot Stats View
@available(iOS 16.0, *)
struct TimeSlotStatsView: View {
    let timeSlotStats: TimeSlotStats

    private var chartData: [(slot: String, avg: Double, count: Int)] {
        timeSlotStats.chartData
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("时段分析")
                .font(.headline)
                .foregroundColor(.primary)

            Chart(chartData, id: \.slot) { item in
                BarMark(
                    x: .value("时段", item.slot),
                    y: .value("平均心情", item.avg)
                )
                .foregroundStyle(Color.purple.gradient)
                .cornerRadius(4)

                // 数值标注
                .annotation(position: .top) {
                    VStack(spacing: 2) {
                        Text(String(format: "%.1f", item.avg))
                            .font(.caption2)
                            .fontWeight(.semibold)
                        Text("\(item.count)次")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .chartYScale(domain: 0...5)
            .frame(height: 200)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Heatmap Calendar View
struct HeatmapCalendarView: View {
    let cells: [HeatmapCell]
    let year: Int

    private let columns = Array(repeating: GridItem(.fixed(20), spacing: 4), count: 53)
    private let weekDays = ["一", "二", "三", "四", "五", "六", "日"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("记录热力图 - \(year)年")
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 4) {
                    // 星期标签
                    HStack(spacing: 4) {
                        ForEach(weekDays, id: \.self) { day in
                            Text(day)
                                .font(.system(size: 8))
                                .frame(width: 20, height: 20)
                                .foregroundColor(.secondary)
                        }
                    }

                    // 热力图网格
                    LazyVGrid(columns: columns, spacing: 4) {
                        ForEach(cells) { cell in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(hex: cell.color))
                                .frame(width: 20, height: 20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
                                )
                        }
                    }

                    // 图例
                    HStack(spacing: 8) {
                        Text("少")
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        ForEach(0..<5, id: \.self) { level in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(colorForLevel(level))
                                .frame(width: 12, height: 12)
                        }

                        Text("多")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    private func colorForLevel(_ level: Int) -> Color {
        switch level {
        case 0: return Color(hex: "#EBEDF0")
        case 1: return Color(hex: "#9BE9A8")
        case 2: return Color(hex: "#40C463")
        case 3: return Color(hex: "#30A14E")
        case 4: return Color(hex: "#216E39")
        default: return Color(hex: "#EBEDF0")
        }
    }
}

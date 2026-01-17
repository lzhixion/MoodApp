//
//  SkeletonView.swift
//  MoodApp
//
//  加载骨架屏组件
//

import SwiftUI

// MARK: - 基础骨架屏视图
struct SkeletonView: View {
    var body: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                ShimmerView()
            )
    }
}

// MARK: - 闪烁动画视图
struct ShimmerView: View {
    @State private var isAnimating = false

    var body: some View {
        GeometryReader { geometry in
            LinearGradient(
                colors: [
                    Color.clear,
                    Color.white.opacity(0.3),
                    Color.clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geometry.size.width * 2)
            .offset(x: isAnimating ? geometry.size.width : -geometry.size.width)
            .animation(
                Animation.linear(duration: 1.5)
                    .repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
        }
    }
}

// MARK: - 卡片骨架屏
struct CardSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题行
            HStack {
                SkeletonView()
                    .frame(width: 60, height: 12)
                    .cornerRadius(6)

                Spacer()

                SkeletonView()
                    .frame(width: 80, height: 12)
                    .cornerRadius(6)
            }

            // 内容行
            VStack(alignment: .leading, spacing: 8) {
                SkeletonView()
                    .frame(height: 14)
                    .cornerRadius(7)

                SkeletonView()
                    .frame(width: 200, height: 14)
                    .cornerRadius(7)
            }

            // 标签行
            HStack(spacing: 8) {
                SkeletonView()
                    .frame(width: 60, height: 24)
                    .cornerRadius(12)

                SkeletonView()
                    .frame(width: 50, height: 24)
                    .cornerRadius(12)

                SkeletonView()
                    .frame(width: 70, height: 24)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - 列表骨架屏
struct ListSkeletonView: View {
    let count: Int

    var body: some View {
        VStack(spacing: 16) {
            ForEach(0..<count, id: \.self) { _ in
                CardSkeletonView()
            }
        }
    }
}

// MARK: - 统计卡片骨架屏
struct StatsCardSkeletonView: View {
    var body: some View {
        HStack(spacing: 20) {
            VStack(spacing: 8) {
                SkeletonView()
                    .frame(width: 60, height: 40)
                    .cornerRadius(8)

                SkeletonView()
                    .frame(width: 80, height: 12)
                    .cornerRadius(6)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 50)

            VStack(spacing: 8) {
                SkeletonView()
                    .frame(width: 60, height: 40)
                    .cornerRadius(8)

                SkeletonView()
                    .frame(width: 80, height: 12)
                    .cornerRadius(6)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - 日历骨架屏
struct CalendarSkeletonView: View {
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        VStack(spacing: 16) {
            // 月份选择器
            HStack {
                SkeletonView()
                    .frame(width: 30, height: 30)
                    .cornerRadius(15)

                Spacer()

                SkeletonView()
                    .frame(width: 120, height: 24)
                    .cornerRadius(12)

                Spacer()

                SkeletonView()
                    .frame(width: 30, height: 30)
                    .cornerRadius(15)
            }
            .padding(.horizontal)

            // 星期标题
            HStack {
                ForEach(0..<7, id: \.self) { _ in
                    SkeletonView()
                        .frame(height: 12)
                        .cornerRadius(6)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)

            // 日历网格
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<35, id: \.self) { _ in
                    SkeletonView()
                        .frame(height: 50)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - 图表骨架屏
struct ChartSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SkeletonView()
                .frame(width: 150, height: 20)
                .cornerRadius(10)

            SkeletonView()
                .frame(height: 200)
                .cornerRadius(12)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - 圆形骨架屏（用于头像等）
struct CircleSkeletonView: View {
    let size: CGFloat

    var body: some View {
        SkeletonView()
            .frame(width: size, height: size)
            .clipShape(Circle())
    }
}

// MARK: - 文本行骨架屏
struct TextLineSkeletonView: View {
    let width: CGFloat?
    let height: CGFloat

    init(width: CGFloat? = nil, height: CGFloat = 14) {
        self.width = width
        self.height = height
    }

    var body: some View {
        Group {
            if let width = width {
                SkeletonView()
                    .frame(width: width, height: height)
            } else {
                SkeletonView()
                    .frame(height: height)
            }
        }
        .cornerRadius(height / 2)
    }
}

// MARK: - 组合使用示例
struct MoodRecordSkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                CircleSkeletonView(size: 40)

                VStack(alignment: .leading, spacing: 6) {
                    TextLineSkeletonView(width: 120, height: 16)
                    TextLineSkeletonView(width: 80, height: 12)
                }

                Spacer()

                SkeletonView()
                    .frame(width: 60, height: 28)
                    .cornerRadius(14)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                TextLineSkeletonView(height: 14)
                TextLineSkeletonView(width: 240, height: 14)
            }

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { _ in
                    SkeletonView()
                        .frame(width: 60, height: 24)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview("基础骨架屏") {
    SkeletonView()
        .frame(width: 200, height: 50)
        .cornerRadius(8)
        .padding()
}

#Preview("卡片骨架屏") {
    CardSkeletonView()
        .padding()
}

#Preview("列表骨架屏") {
    ScrollView {
        ListSkeletonView(count: 5)
            .padding()
    }
}

#Preview("统计卡片骨架屏") {
    StatsCardSkeletonView()
        .padding()
}

#Preview("心情记录骨架屏") {
    MoodRecordSkeletonCard()
        .padding()
}

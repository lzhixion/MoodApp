//
//  OnboardingView.swift
//  MoodApp
//
//  Updated - 温暖治愈风引导页
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [(icon: String, color: Color, title: String, subtitle: String)] = [
        ("square.and.pencil", AppColors.primary, "记录心情", "简单几步，记录每一天的情绪变化"),
        ("chart.bar.fill", AppColors.accentPurple, "发现规律", "通过数据了解自己的情绪模式"),
        ("sparkles", AppColors.accentWarmYellow, "AI 洞察", "智能分析你的情绪趋势，给你温暖的陪伴"),
        ("star.fill", AppColors.moodHappyDeep, "开始旅程", "你的情绪日记，从这里开始")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppColors.warmPink, AppColors.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack(spacing: AppSpacing.xxl) {
                            ZStack {
                                Circle()
                                    .fill(pages[index].color.opacity(0.12))
                                    .frame(width: 140, height: 140)
                                Image(systemName: pages[index].icon)
                                    .font(.system(size: 52))
                                    .foregroundColor(pages[index].color)
                            }

                            Text(pages[index].title)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textPrimary)

                            Text(pages[index].subtitle)
                                .font(AppFonts.bodyRounded())
                                .foregroundColor(AppColors.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, AppSpacing.xxxl)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page dots
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? AppColors.primary : AppColors.textLight.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.top, AppSpacing.xxl)

                Spacer()

                // Button
                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        hasCompletedOnboarding = true
                    }
                } label: {
                    Text(currentPage < pages.count - 1 ? "继续" : "开始使用")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.primary)
                        )
                }
                .padding(.horizontal, AppSpacing.pageMargin)
                .padding(.bottom, 40)
                .accessibilityLabel(currentPage < pages.count - 1 ? "继续" : "开始使用")
                .accessibilityHint(currentPage < pages.count - 1 ? "进入下一页" : "完成引导，进入应用")
            }
        }
    }
}

#Preview {
    OnboardingView()
}
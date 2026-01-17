//
//  OnboardingView.swift
//  MoodApp
//
//  引导页
//

import SwiftUI

// MARK: - Onboarding Page Model
struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
    let color: Color
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "😊",
            title: "记录心情",
            description: "每天记录你的心情，了解自己的情绪变化",
            color: Color(hex: "FFD93D")
        ),
        OnboardingPage(
            icon: "📊",
            title: "数据分析",
            description: "查看心情趋势和统计数据，发现情绪规律",
            color: Color(hex: "74B9FF")
        ),
        OnboardingPage(
            icon: "🏆",
            title: "打卡成就",
            description: "连续打卡获得成就徽章，养成记录习惯",
            color: Color(hex: "6BCB77")
        ),
        OnboardingPage(
            icon: "🌟",
            title: "开始使用",
            description: "准备好开始你的心情记录之旅了吗？",
            color: Color(hex: "FF9F43")
        )
    ]

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    pages[currentPage].color.opacity(0.3),
                    pages[currentPage].color.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: currentPage)

            VStack(spacing: 0) {
                // Skip Button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button(action: {
                            hasCompletedOnboarding = true
                        }) {
                            Text("跳过")
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: "636E72"))
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 20)
                    }
                }

                Spacer()

                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        VStack(spacing: 30) {
                            // Icon
                            Text(page.icon)
                                .font(.system(size: 100))
                                .padding(.bottom, 20)

                            // Title
                            Text(page.title)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color(hex: "2D3436"))

                            // Description
                            Text(page.description)
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "636E72"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 400)

                Spacer()

                // Page Indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color(hex: "FF9F43") : Color.gray.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(), value: currentPage)
                    }
                }
                .padding(.bottom, 30)

                // Action Button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        hasCompletedOnboarding = true
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "下一步" : "开始使用")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "FF9F43"))
                        )
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    OnboardingView()
}

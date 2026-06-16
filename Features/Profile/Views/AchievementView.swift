//
//  AchievementView.swift
//  MoodApp
//
//  成就系统
//

import SwiftUI
import Combine

// MARK: - Achievement Model
struct Achievement: Identifiable {
    let id: Int
    let title: String
    let description: String
    let icon: String
    let requiredDays: Int
    var isUnlocked: Bool
    var unlockedDate: Date?
}

// MARK: - Achievement View
struct AchievementView: View {
    @StateObject private var viewModel = AchievementViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 统计卡片
                    statsCard

                    // 成就列表
                    achievementsSection
                }
                .padding(AppSpacing.pageMargin)
                .padding(.bottom, 100)
            }
            .background(AppColors.background)
            .navigationTitle("成就系统")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.loadAchievements()
            }
        }
    }

    // MARK: - Stats Card
    private var statsCard: some View {
        HStack(spacing: 20) {
            VStack(spacing: 8) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Color(hex: "FFD700"))
                Text("\(viewModel.unlockedCount)/\(viewModel.totalCount)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.primary)
                Text("已解锁")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 80)

            VStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 32))
                    .foregroundColor(AppColors.primary)
                Text("\(viewModel.consecutiveDays)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.primaryLight)
                Text("连续打卡")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.xl)
    }

    // MARK: - Achievements Section
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("成就列表")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            LazyVStack(spacing: 12) {
                ForEach(viewModel.achievements) { achievement in
                    AchievementCard(achievement: achievement, currentDays: viewModel.consecutiveDays)
                }
            }
        }
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let achievement: Achievement
    let currentDays: Int

    private var progress: Double {
        min(Double(currentDays) / Double(achievement.requiredDays), 1.0)
    }

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? AppColors.primary.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 60, height: 60)

                Image(systemName: achievement.icon)
                    .font(.system(size: 24))
                    .foregroundColor(achievement.isUnlocked ? AppColors.primary : AppColors.textLight)
                    .opacity(achievement.isUnlocked ? 1 : 0.5)
            }

            // Content
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(achievement.title)
                        .font(AppFonts.body())
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.textPrimary)

                    Spacer()

                    if achievement.isUnlocked {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }

                Text(achievement.description)
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)

                if !achievement.isUnlocked {
                    // Progress Bar
                    VStack(alignment: .leading, spacing: 4) {
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 6)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(AppColors.primary)
                                    .frame(width: geometry.size.width * progress, height: 6)
                            }
                        }
                        .frame(height: 6)

                        Text("\(currentDays)/\(achievement.requiredDays) 天")
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.textLight)
                    }
                } else if let date = achievement.unlockedDate {
                    Text("解锁于 \(date.formatted(.dateTime.month().day()))")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textLight)
                }
            }
        }
        .padding(AppSpacing.lg)
        .warmCard(cornerRadius: AppRadius.md)
    }
}

// MARK: - View Model
@MainActor
class AchievementViewModel: ObservableObject {
    @Published var achievements: [Achievement] = []
    @Published var consecutiveDays: Int = 0

    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }

    var totalCount: Int {
        achievements.count
    }

    func loadAchievements() async {
        // Load consecutive days from stats
        do {
            let response: APIResponse<StatsSummary> = try await NetworkManager.shared.request(endpoint: .statsSummary)
            if let stats = response.data {
                self.consecutiveDays = stats.consecutiveDays
                updateAchievements()
            }
        } catch {
            print("Failed to load stats: \(error)")
        }
    }

    private func updateAchievements() {
        achievements = [
            Achievement(
                id: 1,
                title: "初心者",
                description: "连续记录 3 天",
                icon: "leaf.fill",
                requiredDays: 3,
                isUnlocked: consecutiveDays >= 3,
                unlockedDate: consecutiveDays >= 3 ? Date() : nil
            ),
            Achievement(
                id: 2,
                title: "坚持者",
                description: "连续记录 7 天",
                icon: "flame.fill",
                requiredDays: 7,
                isUnlocked: consecutiveDays >= 7,
                unlockedDate: consecutiveDays >= 7 ? Date() : nil
            ),
            Achievement(
                id: 3,
                title: "习惯养成",
                description: "连续记录 21 天",
                icon: "checkmark.seal.fill",
                requiredDays: 21,
                isUnlocked: consecutiveDays >= 21,
                unlockedDate: consecutiveDays >= 21 ? Date() : nil
            ),
            Achievement(
                id: 4,
                title: "月度达人",
                description: "连续记录 30 天",
                icon: "medal.fill",
                requiredDays: 30,
                isUnlocked: consecutiveDays >= 30,
                unlockedDate: consecutiveDays >= 30 ? Date() : nil
            ),
            Achievement(
                id: 5,
                title: "季度冠军",
                description: "连续记录 90 天",
                icon: "trophy.fill",
                requiredDays: 90,
                isUnlocked: consecutiveDays >= 90,
                unlockedDate: consecutiveDays >= 90 ? Date() : nil
            ),
            Achievement(
                id: 6,
                title: "半年坚守",
                description: "连续记录 180 天",
                icon: "star.circle.fill",
                requiredDays: 180,
                isUnlocked: consecutiveDays >= 180,
                unlockedDate: consecutiveDays >= 180 ? Date() : nil
            ),
            Achievement(
                id: 7,
                title: "年度大师",
                description: "连续记录 365 天",
                icon: "crown.fill",
                requiredDays: 365,
                isUnlocked: consecutiveDays >= 365,
                unlockedDate: consecutiveDays >= 365 ? Date() : nil
            ),
            Achievement(
                id: 8,
                title: "传奇记录者",
                description: "连续记录 500 天",
                icon: "sparkles",
                requiredDays: 500,
                isUnlocked: consecutiveDays >= 500,
                unlockedDate: consecutiveDays >= 500 ? Date() : nil
            ),
            Achievement(
                id: 9,
                title: "终身成就",
                description: "连续记录 1000 天",
                icon: "diamond.fill",
                requiredDays: 1000,
                isUnlocked: consecutiveDays >= 1000,
                unlockedDate: consecutiveDays >= 1000 ? Date() : nil
            )
        ]
    }
}

#Preview {
    AchievementView()
}

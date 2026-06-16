//
//  ProfileView.swift
//  MoodApp
//
//  Updated - 呼吸感 + 粒度感优化
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showLogoutAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.sectionSpacing) {
                userHeader
                menuSection
            }
            .padding(.horizontal, AppSpacing.pageMargin)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, 100)
        }
        .background(AppColors.background)
        .navigationTitle("我的")
        .navigationBarTitleDisplayMode(.large)
        .task { await viewModel.loadUser() }
        .alert("确认退出", isPresented: $showLogoutAlert) {
            Button("取消", role: .cancel) {}
            Button("退出", role: .destructive) {
                Task { await viewModel.logout { appState.logout() } }
            }
        } message: {
            Text("确定要退出登录吗？")
        }
    }

    private var userHeader: some View {
        VStack(spacing: AppSpacing.lg) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.primaryLight, AppColors.accentPurple.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 88, height: 88)

                if let avatar = viewModel.user?.avatar, !avatar.isEmpty {
                    AsyncImage(url: URL(string: avatar)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Image(systemName: "person.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.white)
                }
            }

            Text(viewModel.user?.displayName ?? "用户")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            if let summary = viewModel.summary {
                HStack(spacing: AppSpacing.xxxl) {
                    statItem(value: "\(summary.totalRecords)", label: "记录")
                    statItem(value: "\(summary.totalDays)", label: "天数")
                    statItem(value: "\(summary.consecutiveDays)", label: "连续")
                }
            }
        }
        .padding(.vertical, AppSpacing.xxl)
        .frame(maxWidth: .infinity)
        .warmCard(cornerRadius: AppRadius.xl)
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppFonts.numberSmall())
                .foregroundColor(AppColors.textPrimary)
            Text(label)
                .font(AppFonts.small())
                .foregroundColor(AppColors.textLight)
        }
    }

    private var menuSection: some View {
        VStack(spacing: AppSpacing.md) {
            NavigationLink(destination: AchievementView()) {
                ProfileMenuRow(icon: "trophy.fill", color: AppColors.medalGold, title: "成就徽章")
            }
            NavigationLink(destination: RankingView()) {
                ProfileMenuRow(icon: "chart.bar.fill", color: AppColors.accentPurple, title: "排行榜")
            }
            NavigationLink(destination: ReportListView()) {
                ProfileMenuRow(icon: "sparkles", color: AppColors.accentPurple, title: "AI 周报 · 洞察")
            }
            NavigationLink(destination: MoodConfigView()) {
                ProfileMenuRow(icon: "slider.horizontal.3", color: AppColors.accentBlueGray, title: "心情/标签配置")
            }

            Button {
                showLogoutAlert = true
            } label: {
                HStack {
                    Image(systemName: "arrow.right.square")
                        .font(.system(size: 20))
                        .foregroundColor(.red.opacity(0.7))
                    Text("退出登录")
                        .font(AppFonts.subtitle())
                        .foregroundColor(.red.opacity(0.7))
                    Spacer()
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.xl)
                .warmCard(cornerRadius: AppRadius.lg)
            }
            .accessibilityLabel("退出登录")
            .accessibilityHint("双击后将弹出确认对话框")
            .padding(.top, AppSpacing.md)
        }
    }
}

// MARK: - Profile Menu Row
struct ProfileMenuRow: View {
    let icon: String
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm))

            Text(title)
                .font(AppFonts.subtitle())
                .foregroundColor(AppColors.textPrimary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppColors.textLight)
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.xl)
        .warmCard(cornerRadius: AppRadius.lg)
    }
}

// MARK: - Preview
#Preview {
    ProfileView()
        .environmentObject(AppState())
}
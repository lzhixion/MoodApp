//
//  ProfileView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showLogoutAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 用户信息
                userInfoSection

                // 设置列表
                settingsSection

                // 退出登录
                logoutButton

                // 底部占位空间，确保滚动时内容不被TabBar遮挡
                Spacer()
                    .frame(height: 100)
            }
            .padding(AppSpacing.pageMargin)
        }
        .background(AppColors.background)
        .navigationTitle("我的")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadUser()
        }
        .alert("确认退出", isPresented: $showLogoutAlert) {
            Button("取消", role: .cancel) {}
            Button("退出", role: .destructive) {
                Task {
                    await viewModel.logout {
                        appState.logout()
                    }
                }
            }
        } message: {
            Text("确定要退出登录吗？")
        }
    }

    // MARK: - User Info Section
    private var userInfoSection: some View {
        VStack(spacing: 16) {
            // 头像
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 80, height: 80)

                Text("👤")
                    .font(.system(size: 40))
            }

            // 昵称
            Text(viewModel.user?.displayName ?? "心情记录用户")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            // 用户名
            Text("@\(viewModel.user?.username ?? "")")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(spacing: 0) {
            // 成就系统
            NavigationLink(destination: AchievementView()) {
                SettingRow(
                    icon: "🏆",
                    title: "成就系统",
                    showArrow: true
                )
            }

            Divider().padding(.leading, 50)

            // 排行榜
            NavigationLink(destination: RankingView()) {
                SettingRow(
                    icon: "📊",
                    title: "排行榜",
                    showArrow: true
                )
            }

            Divider().padding(.leading, 50)

            // 提醒设置
            NavigationLink(destination: ReminderSettingsView(viewModel: viewModel)) {
                SettingRow(
                    icon: "🔔",
                    title: "提醒设置",
                    showArrow: true
                )
            }

            Divider().padding(.leading, 50)

            // 深色模式
            SettingRow(
                icon: "🌙",
                title: "深色模式",
                showArrow: false
            ) {
                Toggle("", isOn: .constant(false))
                    .labelsHidden()
            }

            Divider().padding(.leading, 50)

            // 用户协议
            NavigationLink(destination: WebPageView(title: "用户协议", url: "https://example.com/terms")) {
                SettingRow(
                    icon: "📋",
                    title: "用户协议",
                    showArrow: true
                )
            }

            Divider().padding(.leading, 50)

            // 隐私政策
            NavigationLink(destination: WebPageView(title: "隐私政策", url: "https://example.com/privacy")) {
                SettingRow(
                    icon: "🔒",
                    title: "隐私政策",
                    showArrow: true
                )
            }

            Divider().padding(.leading, 50)

            // 关于我们
            NavigationLink(destination: AboutView()) {
                SettingRow(
                    icon: "ℹ️",
                    title: "关于我们",
                    showArrow: true
                )
            }
        }
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Logout Button
    private var logoutButton: some View {
        Button(action: {
            showLogoutAlert = true
        }) {
            Text("退出登录")
                .font(AppFonts.body())
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
        }
    }
}

// MARK: - Setting Row
struct SettingRow<Accessory: View>: View {
    let icon: String
    let title: String
    let showArrow: Bool
    let accessory: () -> Accessory

    init(
        icon: String,
        title: String,
        showArrow: Bool,
        @ViewBuilder accessory: @escaping () -> Accessory = { EmptyView() }
    ) {
        self.icon = icon
        self.title = title
        self.showArrow = showArrow
        self.accessory = accessory
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 20))
                .frame(width: 30)

            Text(title)
                .font(AppFonts.body())
                .foregroundColor(AppColors.textPrimary)

            Spacer()

            accessory()

            if showArrow {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppColors.textLight)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Reminder Settings View
struct ReminderSettingsView: View {
    @ObservedObject var viewModel: ProfileViewModel

    var body: some View {
        Form {
            Section {
                Toggle("每日提醒", isOn: $viewModel.reminderEnabled)
                    .onChange(of: viewModel.reminderEnabled) { _ in
                        viewModel.saveReminderSettings()
                    }

                if viewModel.reminderEnabled {
                    DatePicker("提醒时间", selection: $viewModel.reminderTime, displayedComponents: .hourAndMinute)
                        .onChange(of: viewModel.reminderTime) { _ in
                            viewModel.saveReminderSettings()
                        }
                }
            }

            Section {
                Toggle("周报提醒", isOn: .constant(true))
            } footer: {
                Text("每周一生成周报时通知")
            }
        }
        .navigationTitle("提醒设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Web Page View
struct WebPageView: View {
    let title: String
    let url: String

    var body: some View {
        Text("加载 \(url)")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - About View
struct AboutView: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            // Logo
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 100, height: 100)

                Text("💭")
                    .font(.system(size: 50))
            }

            // App名称
            Text("心情记录")
                .font(AppFonts.largeTitle())
                .foregroundColor(AppColors.textPrimary)

            // 版本号
            Text("版本 1.0.0")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)

            // Slogan
            Text("每天一点，记录一生")
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)

            Spacer()

            // 版权信息
            Text("© 2026 MoodApp Team")
                .font(AppFonts.small())
                .foregroundColor(AppColors.textLight)
                .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity)
        .navigationTitle("关于我们")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppState())
}

//
//  MoodApp.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI
import Combine

@main
struct MoodApp: App {
    @StateObject private var appState = AppState()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some Scene {
        WindowGroup {
            if !hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(appState)
            } else {
                SplashView()
                    .environmentObject(appState)
                    .toast()
                    .networkStatus()
            }
        }
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User?
    private var cancellables = Set<AnyCancellable>()

    init() {
        checkLoginStatus()
        setupTokenExpirationListener()
    }

    func checkLoginStatus() {
        isLoggedIn = TokenManager.shared.hasValidToken()
    }

    func logout() {
        TokenManager.shared.clearTokens()
        currentUser = nil
        isLoggedIn = false
    }

    // 监听Token失效通知
    private func setupTokenExpirationListener() {
        NotificationCenter.default.publisher(for: .tokenExpired)
            .sink { [weak self] _ in
                DispatchQueue.main.async {
                    self?.logout()
                    ToastManager.shared.error("登录已过期，请重新登录")
                }
            }
            .store(in: &cancellables)
    }
}

// MARK: - Notification Name Extension
extension Notification.Name {
    static let tokenExpired = Notification.Name("com.mood.tokenExpired")
    static let configsUpdated = Notification.Name("com.mood.configsUpdated")
}

// MARK: - Root View
struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if appState.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: appState.isLoggedIn)
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var homeNavPath = NavigationPath()
    @State private var calendarNavPath = NavigationPath()
    @State private var statsNavPath = NavigationPath()
    @State private var profileNavPath = NavigationPath()

    private let tabItems: [(title: String, icon: String)] = [
        ("记录", "square.and.pencil"),
        ("日历", "calendar"),
        ("统计", "chart.bar"),
        ("我的", "person")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                NavigationStack(path: $homeNavPath) {
                    HomeView()
                }
                .tag(0)

                NavigationStack(path: $calendarNavPath) {
                    CalendarView()
                }
                .tag(1)

                NavigationStack(path: $statsNavPath) {
                    StatsView()
                }
                .tag(2)

                NavigationStack(path: $profileNavPath) {
                    ProfileView()
                }
                .tag(3)
            }
            .toolbar(.hidden, for: .tabBar)

            customTabBar
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabItems.count, id: \.self) { index in
                let isSelected = selectedTab == index
                Button {
                    if isSelected {
                        popToRoot(for: index)
                    } else {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            selectedTab = index
                        }
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            // 选中背景圆
                            if isSelected {
                                Circle()
                                    .fill(AppColors.primary.opacity(0.12))
                                    .frame(width: 44, height: 44)
                            }

                            Image(systemName: isSelected
                                  ? "\(tabItems[index].icon).fill"
                                  : tabItems[index].icon)
                                .font(.system(size: 22, weight: .medium))
                                .symbolEffect(.bounce, value: isSelected)
                        }

                        Text(tabItems[index].title)
                            .font(.system(size: 11, weight: isSelected ? .semibold : .medium, design: .rounded))
                    }
                    .foregroundColor(isSelected ? AppColors.primary : AppColors.textLight)
                    .frame(maxWidth: .infinity)
                    .frame(height: AppSpacing.minTouchTarget + 16)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tabItems[index].title)
                .accessibilityHint(isSelected ? "已选中" : "双击切换到\(tabItems[index].title)页面")
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: -2)
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 4)
        )
        .padding(.horizontal, AppSpacing.lg)
        .padding(.bottom, 4)
    }

    private func popToRoot(for tab: Int) {
        switch tab {
        case 0: homeNavPath = NavigationPath()
        case 1: calendarNavPath = NavigationPath()
        case 2: statsNavPath = NavigationPath()
        case 3: profileNavPath = NavigationPath()
        default: break
        }
    }
}

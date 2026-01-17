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

    // 为每个Tab维护独立的NavigationPath
    @State private var homeNavPath = NavigationPath()
    @State private var calendarNavPath = NavigationPath()
    @State private var statsNavPath = NavigationPath()
    @State private var profileNavPath = NavigationPath()

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack(path: $homeNavPath) {
                HomeView()
            }
            .tabItem {
                Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                Text("记录")
            }
            .tag(0)

            NavigationStack(path: $calendarNavPath) {
                CalendarView()
            }
            .tabItem {
                Image(systemName: selectedTab == 1 ? "calendar.circle.fill" : "calendar.circle")
                Text("日历")
            }
            .tag(1)

            NavigationStack(path: $statsNavPath) {
                StatsView()
            }
            .tabItem {
                Image(systemName: selectedTab == 2 ? "chart.bar.fill" : "chart.bar")
                Text("统计")
            }
            .tag(2)

            NavigationStack(path: $profileNavPath) {
                ProfileView()
            }
            .tabItem {
                Image(systemName: selectedTab == 3 ? "person.fill" : "person")
                Text("我的")
            }
            .tag(3)
        }
        .tint(AppColors.primary)
        .onChange(of: selectedTab) { newValue in
            // 每次切换tab时，清空该tab的导航栈，确保返回根页面
            popToRoot(for: newValue)
        }
    }

    // 返回指定tab的根页面
    private func popToRoot(for tab: Int) {
        switch tab {
        case 0:
            homeNavPath = NavigationPath()
        case 1:
            calendarNavPath = NavigationPath()
        case 2:
            statsNavPath = NavigationPath()
        case 3:
            profileNavPath = NavigationPath()
        default:
            break
        }
    }
}

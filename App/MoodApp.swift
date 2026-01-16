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

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User?

    init() {
        checkLoginStatus()
    }

    func checkLoginStatus() {
        isLoggedIn = TokenManager.shared.hasValidToken()
    }

    func logout() {
        TokenManager.shared.clearTokens()
        currentUser = nil
        isLoggedIn = false
    }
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

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("记录")
                }
                .tag(0)

            CalendarView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "calendar.circle.fill" : "calendar.circle")
                    Text("日历")
                }
                .tag(1)

            StatsView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "chart.bar.fill" : "chart.bar")
                    Text("统计")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "person.fill" : "person")
                    Text("我的")
                }
                .tag(3)
        }
        .tint(AppColors.primary)
    }
}

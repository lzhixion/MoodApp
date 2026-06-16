//
//  SplashView.swift
//  MoodApp
//
//  启动页 - 温暖治愈风
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject var appState: AppState
    @State private var isActive = false
    @State private var scale: CGFloat = 0.6
    @State private var opacity: Double = 0

    var body: some View {
        if isActive {
            Group {
                if appState.isLoggedIn {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
        } else {
            ZStack {
                LinearGradient(
                    colors: [
                        AppColors.warmPink,
                        Color(hex: "FFD1C1"),
                        AppColors.primaryLight
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 160, height: 160)

                        Image(systemName: "sun.max.fill")
                            .font(.system(size: 64))
                            .foregroundColor(AppColors.primary)
                    }
                    .scaleEffect(scale)
                    .opacity(opacity)

                    Text("Mood")
                        .font(.system(size: 40, weight: .bold, design: .serif))
                        .foregroundColor(AppColors.textPrimary)
                        .opacity(opacity)

                    Text("记录每一刻的心情")
                        .font(AppFonts.bodyRounded())
                        .foregroundColor(AppColors.textSecondary)
                        .opacity(opacity)
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                    scale = 1.0
                    opacity = 1.0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
        .environmentObject(AppState())
}
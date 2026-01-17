//
//  SplashView.swift
//  MoodApp
//
//  启动页
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject var appState: AppState
    @State private var isActive = false
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5

    var body: some View {
        if isActive {
            Group {
                if appState.isLoggedIn {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .animation(.easeInOut, value: appState.isLoggedIn)
        } else {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(hex: "FF9F43").opacity(0.8),
                        Color(hex: "74B9FF").opacity(0.6)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    // Logo
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 140, height: 140)

                        Text("💭")
                            .font(.system(size: 70))
                    }
                    .scaleEffect(scale)
                    .opacity(opacity)

                    // App Name
                    Text("心情记录")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(opacity)

                    Text("每天一点，记录一生")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(opacity)
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) {
                    scale = 1.0
                    opacity = 1.0
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation {
                        isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
}

//
//  LoginView.swift
//  MoodApp
//
//  Updated - 温暖治愈风登录页
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = LoginViewModel()
    @State private var isRegistering = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppColors.warmPink, AppColors.background],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    Spacer().frame(height: 60)

                    // Logo area
                    VStack(spacing: AppSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(AppColors.primary.opacity(0.15))
                                .frame(width: 100, height: 100)
                            Image(systemName: "sun.max.fill")
                                .font(.system(size: 44))
                                .foregroundColor(AppColors.primary)
                        }
                        Text("Mood")
                            .font(.system(size: 36, weight: .bold, design: .serif))
                            .foregroundColor(AppColors.textPrimary)
                        Text(isRegistering ? "创建你的情绪日记" : "欢迎回来")
                            .font(AppFonts.bodyRounded())
                            .foregroundColor(AppColors.textSecondary)
                    }

                    // Form
                    VStack(spacing: AppSpacing.lg) {
                        WarmTextField(
                            icon: "person.fill",
                            placeholder: "用户名",
                            text: $viewModel.username
                        )

                        WarmSecureField(
                            icon: "lock.fill",
                            placeholder: "密码",
                            text: $viewModel.password
                        )

                        if isRegistering {
                            WarmTextField(
                                icon: "face.smiling",
                                placeholder: "昵称（选填）",
                                text: $viewModel.nickname
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)

                    // Buttons
                    VStack(spacing: AppSpacing.lg) {
                        Button {
                            Task {
                                if isRegistering {
                                    await viewModel.register { user in
                                        if let user = user {
                                            appState.currentUser = user
                                            appState.isLoggedIn = true
                                        }
                                    }
                                } else {
                                    await viewModel.login { user in
                                        if let user = user {
                                            appState.currentUser = user
                                            appState.isLoggedIn = true
                                        }
                                    }
                                }
                                appState.checkLoginStatus()
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(isRegistering ? "注册" : "登录")
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.lg)
                                    .fill(AppColors.primary)
                            )
                        }
                        .disabled(!viewModel.isFormValid)
                        .accessibilityLabel(isRegistering ? "注册" : "登录")
                        .accessibilityHint(isRegistering ? "双击创建新账号" : "双击登录你的账号")

                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                isRegistering.toggle()
                                viewModel.isRegisterMode = isRegistering
                                viewModel.toggleMode()
                            }
                        } label: {
                            Text(isRegistering ? "已有账号？去登录" : "还没有账号？去注册")
                                .font(AppFonts.caption())
                                .foregroundColor(AppColors.primary)
                        }
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)
                }
            }
        }
        .alert("提示", isPresented: $viewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

// MARK: - Warm Text Field
struct WarmTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(AppColors.textLight)
                .frame(width: 20)

            TextField(placeholder, text: $text)
                .font(AppFonts.bodyRounded())
        }
        .padding(AppSpacing.lg)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
        .shadow(color: AppShadow.low.color, radius: AppShadow.low.radius, y: AppShadow.low.y)
    }
}

// MARK: - Warm Secure Field
struct WarmSecureField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(AppColors.textLight)
                .frame(width: 20)

            SecureField(placeholder, text: $text)
                .font(AppFonts.bodyRounded())
        }
        .padding(AppSpacing.lg)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
        .shadow(color: AppShadow.low.color, radius: AppShadow.low.radius, y: AppShadow.low.y)
    }
}

// MARK: - Preview
#Preview {
    LoginView()
        .environmentObject(AppState())
}
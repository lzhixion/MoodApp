//
//  LoginView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = LoginViewModel()
    @FocusState private var focusedField: Field?

    enum Field {
        case username, password, confirmPassword, nickname
    }

    var body: some View {
        NavigationView {
            ZStack {
                // 背景
                backgroundGradient

                ScrollView {
                    VStack(spacing: 40) {
                        Spacer().frame(height: 60)

                        // Logo区域
                        logoSection

                        // 输入区域
                        inputSection

                        // 登录/注册按钮
                        actionButton

                        // 切换模式
                        toggleModeButton

                        Spacer()

                        // 协议
                        agreementSection
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)
                }
            }
            .navigationBarHidden(true)
            .onTapGesture {
                hideKeyboard()
            }
            .alert("提示", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Background
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                AppColors.primary.opacity(0.1),
                Color.white
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: - Logo Section
    private var logoSection: some View {
        VStack(spacing: 16) {
            // Logo
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 100, height: 100)

                Text("💭")
                    .font(.system(size: 50))
            }

            // 标题
            Text("心情记录")
                .font(AppFonts.largeTitle())
                .foregroundColor(AppColors.textPrimary)

            // 副标题
            Text("每天一点，记录一生")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
    }

    // MARK: - Input Section
    private var inputSection: some View {
        VStack(spacing: 16) {
            // 用户名输入
            HStack(spacing: 12) {
                Image(systemName: "person")
                    .foregroundColor(AppColors.textSecondary)
                    .frame(width: 24)

                TextField("请输入用户名", text: $viewModel.username)
                    .font(AppFonts.body())
                    .textContentType(.username)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .focused($focusedField, equals: .username)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)

            // 密码输入
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .foregroundColor(AppColors.textSecondary)
                    .frame(width: 24)

                SecureField("请输入密码", text: $viewModel.password)
                    .font(AppFonts.body())
                    .textContentType(viewModel.isRegisterMode ? .newPassword : .password)
                    .focused($focusedField, equals: .password)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)

            // 注册模式额外字段
            if viewModel.isRegisterMode {
                // 确认密码
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: 24)

                    SecureField("请确认密码", text: $viewModel.confirmPassword)
                        .font(AppFonts.body())
                        .textContentType(.newPassword)
                        .focused($focusedField, equals: .confirmPassword)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)

                // 昵称（可选）
                HStack(spacing: 12) {
                    Image(systemName: "face.smiling")
                        .foregroundColor(AppColors.textSecondary)
                        .frame(width: 24)

                    TextField("昵称（可选）", text: $viewModel.nickname)
                        .font(AppFonts.body())
                        .focused($focusedField, equals: .nickname)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            }

            // 输入提示
            if viewModel.isRegisterMode {
                VStack(alignment: .leading, spacing: 4) {
                    Text("用户名：3-20个字符")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textLight)
                    Text("密码：6-20个字符")
                        .font(AppFonts.small())
                        .foregroundColor(AppColors.textLight)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
    }

    // MARK: - Action Button
    private var actionButton: some View {
        Button(action: {
            Task {
                if viewModel.isRegisterMode {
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
            }
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(viewModel.isRegisterMode ? "注 册" : "登 录")
                        .font(AppFonts.body())
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(viewModel.isFormValid ? AppColors.primary : AppColors.primary.opacity(0.5))
            )
        }
        .disabled(!viewModel.isFormValid)
    }

    // MARK: - Toggle Mode Button
    private var toggleModeButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.3)) {
                viewModel.toggleMode()
            }
        }) {
            HStack(spacing: 4) {
                Text(viewModel.isRegisterMode ? "已有账号？" : "没有账号？")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)

                Text(viewModel.isRegisterMode ? "立即登录" : "立即注册")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.primary)
                    .fontWeight(.medium)
            }
        }
    }

    // MARK: - Agreement Section
    private var agreementSection: some View {
        HStack(spacing: 4) {
            Text(viewModel.isRegisterMode ? "注册即表示同意" : "登录即表示同意")
                .font(AppFonts.small())
                .foregroundColor(AppColors.textLight)

            Button("《用户协议》") {
                // 打开用户协议
            }
            .font(AppFonts.small())
            .foregroundColor(AppColors.primary)

            Text("和")
                .font(AppFonts.small())
                .foregroundColor(AppColors.textLight)

            Button("《隐私政策》") {
                // 打开隐私政策
            }
            .font(AppFonts.small())
            .foregroundColor(AppColors.primary)
        }
        .padding(.bottom, 30)
    }
}

#Preview {
    LoginView()
        .environmentObject(AppState())
}

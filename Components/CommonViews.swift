//
//  LoadingView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

// MARK: - Loading View
struct LoadingView: View {
    var message: String = "加载中..."

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                .scaleEffect(1.2)

            Text(message)
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String?
    var buttonAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            Text(icon)
                .font(.system(size: 60))

            Text(title)
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            Text(message)
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            if let buttonTitle = buttonTitle, let action = buttonAction {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(AppFonts.body())
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(AppColors.primary)
                        .cornerRadius(10)
                }
                .padding(.top, 8)
            }
        }
        .padding(AppSpacing.pageMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 50))
                .foregroundColor(AppColors.textLight)

            Text("出错了")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            Text(message)
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            Button(action: retryAction) {
                Text("重试")
                    .font(AppFonts.body())
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(AppColors.primary)
                    .cornerRadius(10)
            }
        }
        .padding(AppSpacing.pageMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Toast View
struct ToastView: View {
    let message: String
    let isSuccess: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(.white)

            Text(message)
                .font(AppFonts.body())
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(isSuccess ? AppColors.moodCalm : Color.red)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Previews
#Preview("Loading") {
    LoadingView()
}

#Preview("Empty") {
    EmptyStateView(
        icon: "📝",
        title: "还没有记录",
        message: "去记录今天的心情吧",
        buttonTitle: "去记录"
    ) {}
}

#Preview("Error") {
    ErrorView(message: "网络连接失败") {}
}

#Preview("Toast") {
    VStack {
        ToastView(message: "记录成功", isSuccess: true)
        ToastView(message: "记录失败", isSuccess: false)
    }
}

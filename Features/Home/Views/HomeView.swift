//
//  HomeView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // 主内容区域
                ScrollView {
                    VStack(spacing: 24) {
                        // 问候区域
                        greetingSection

                        // 心情选择区域
                        moodSelectorSection

                        // 标签选择区域
                        tagSelectorSection

                        // 备注输入区域
                        noteInputSection
                    }
                    .padding(.horizontal, AppSpacing.pageMargin)
                    .padding(.top, 20)
                    .padding(.bottom, 100) // 为底部按钮留出空间
                }
                .background(AppColors.background)
                .onTapGesture {
                    hideKeyboard()
                }

                // 固定在底部的提交按钮
                VStack(spacing: 0) {
                    // 渐变遮罩，产生阴影效果
                    LinearGradient(
                        gradient: Gradient(colors: [
                            AppColors.background.opacity(0),
                            AppColors.background
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 20)

                    submitButton
                        .padding(.horizontal, AppSpacing.pageMargin)
                        .padding(.bottom, 16)
                        .background(AppColors.background)
                }
            }
            .navigationBarHidden(true)
            .task {
                await viewModel.loadTags()
            }
            .sheet(isPresented: $viewModel.showSuccess) {
                SuccessSheet(consecutiveDays: viewModel.consecutiveDays) {
                    viewModel.showSuccess = false
                }
                .presentationDetents([.medium])
            }
            .alert("提示", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Greeting Section
    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("今天心情怎么样？")
                .font(AppFonts.largeTitle())
                .foregroundColor(AppColors.textPrimary)

            Text(viewModel.currentDateText)
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Mood Selector Section
    private var moodSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if #available(iOS 16.0, *) {
                FlowLayout(spacing: 16) {
                    ForEach(MoodType.allCases, id: \.self) { mood in
                        MoodButton(
                            mood: mood,
                            isSelected: viewModel.selectedMood == mood
                        ) {
                            viewModel.selectMood(mood)
                        }
                    }
                }
            } else {
                // iOS 15 fallback - 使用固定布局
                VStack(spacing: 16) {
                    // 第一排：开心、平静、一般
                    HStack(spacing: 16) {
                        ForEach([MoodType.happy, MoodType.calm, MoodType.neutral], id: \.self) { mood in
                            MoodButton(
                                mood: mood,
                                isSelected: viewModel.selectedMood == mood
                            ) {
                                viewModel.selectMood(mood)
                            }
                        }
                    }

                    // 第二排：低落、难过
                    HStack(spacing: 16) {
                        ForEach([MoodType.low, MoodType.sad], id: \.self) { mood in
                            MoodButton(
                                mood: mood,
                                isSelected: viewModel.selectedMood == mood
                            ) {
                                viewModel.selectMood(mood)
                            }
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Tag Selector Section
    private var tagSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今天做了什么？（可选）")
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)

            FlowLayout(spacing: 10) {
                ForEach(viewModel.tags) { tag in
                    TagChip(
                        tag: tag,
                        isSelected: viewModel.selectedTags.contains(tag.name)
                    ) {
                        viewModel.toggleTag(tag.name)
                    }
                }
            }
        }
    }

    // MARK: - Note Input Section
    private var noteInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("想说点什么？（可选）")
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.note)
                    .font(AppFonts.body())
                    .frame(height: 80)
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppColors.divider, lineWidth: 1)
                    )
                    .onChange(of: viewModel.note) { newValue in
                        if newValue.count > 30 {
                            viewModel.note = String(newValue.prefix(30))
                        }
                    }

                if viewModel.note.isEmpty {
                    Text("记录此刻的心情...")
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.textLight)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false)
                }

                // 字数统计
                Text(viewModel.noteCharacterCount)
                    .font(AppFonts.small())
                    .foregroundColor(AppColors.textLight)
                    .padding(8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        }
    }

    // MARK: - Submit Button
    private var submitButton: some View {
        Button(action: {
            Task {
                await viewModel.submitMood()
            }
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("记录心情")
                        .font(AppFonts.body())
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(viewModel.canSubmit ? AppColors.primary : AppColors.primary.opacity(0.5))
            )
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .disabled(!viewModel.canSubmit)
    }
}

// MARK: - Success Sheet
struct SuccessSheet: View {
    let consecutiveDays: Int
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // 成功图标
            ZStack {
                Circle()
                    .fill(AppColors.moodHappy.opacity(0.2))
                    .frame(width: 100, height: 100)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(AppColors.moodCalm)
            }

            // 成功文案
            Text("记录成功！")
                .font(AppFonts.title())
                .foregroundColor(AppColors.textPrimary)

            Text("今天是你连续记录的第 \(consecutiveDays) 天")
                .font(AppFonts.body())
                .foregroundColor(AppColors.textSecondary)

            Spacer()

            // 按钮
            VStack(spacing: 12) {
                Button(action: onDismiss) {
                    Text("继续记录")
                        .font(AppFonts.body())
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppColors.primary)
                        .cornerRadius(12)
                }

                Button(action: onDismiss) {
                    Text("查看日历")
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppColors.primary.opacity(0.1))
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, AppSpacing.pageMargin)
            .padding(.bottom, 30)
        }
    }
}

// MARK: - Preview
#Preview {
    HomeView()
}

//
//  HomeView.swift
//  MoodApp
//
//  Created on 2026/1/15.
//  Updated on 2026/1/17 - 全面优化
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    // 改为 Set<String> 支持多个分组同时展开，默认全部展开
    @State private var expandedGroups: Set<String> = ["工作学习", "生活娱乐", "情感社交", "其他"]
    @State private var showQuickTemplates = false
    @State private var buttonScale: CGFloat = 1.0

    // 标签分组
    private let tagGroups: [String: [String]] = [
        "工作学习": ["工作", "学习", "阅读", "会议"],
        "生活娱乐": ["运动", "美食", "电影", "游戏", "音乐"],
        "情感社交": ["恋爱", "家人", "社交", "朋友"],
        "其他": ["旅行", "购物", "天气", "睡眠"]
    ]

    // 快捷模板
    private let quickTemplates: [(mood: MoodType, tags: [String], name: String)] = [
        (.happy, ["工作"], "工作顺利"),
        (.calm, ["运动"], "运动放松"),
        (.happy, ["美食"], "美食时光"),
        (.low, ["工作"], "工作压力")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            // 主内容区域
            ScrollView {
                VStack(spacing: 20) {
                    // 优化的问候区域
                    greetingSection

                    // 快捷模板（可展开）
                    if showQuickTemplates {
                        quickTemplatesSection
                    }

                    // 心情选择区域 - 2×3网格布局
                    moodSelectorSection

                    // 分组标签选择区域
                    tagSelectorSection

                    // 备注输入区域
                    noteInputSection

                    // 图片选择区域
                    imagePickerSection
                }
                .padding(.horizontal, AppSpacing.pageMargin)
                .padding(.top, 20)
                .padding(.bottom, 120) // 为底部按钮留出空间
            }
            .background(AppColors.background)
            .onTapGesture {
                hideKeyboard()
            }

            // 固定在底部的操作区
            VStack(spacing: 0) {
                // 渐变遮罩
                LinearGradient(
                    gradient: Gradient(colors: [
                        AppColors.background.opacity(0),
                        AppColors.background
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 20)

                actionButtons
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

    // MARK: - Greeting Section
    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("今天心情怎么样？")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)

                // 优化的日期显示 - 加大字号到14pt
                Text(viewModel.currentDateText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#666666"))
            }

            Spacer()

            // 快捷模板切换按钮
            Button {
                withAnimation(.spring(response: 0.3)) {
                    showQuickTemplates.toggle()
                }
            } label: {
                Image(systemName: showQuickTemplates ? "star.fill" : "star")
                    .font(.system(size: 20))
                    .foregroundColor(showQuickTemplates ? Color(hex: "#FF7F50") : .gray)
            }
        }
    }

    // MARK: - Quick Templates Section
    private var quickTemplatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快捷记录")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(quickTemplates.indices, id: \.self) { index in
                        let template = quickTemplates[index]
                        QuickTemplateCard(
                            emoji: template.mood.emoji,
                            name: template.name
                        ) {
                            applyTemplate(template)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Mood Selector Section (2×3 Grid)
    private var moodSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 2×3网格布局
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(MoodType.allCases, id: \.self) { mood in
                    ImprovedMoodButton(
                        mood: mood,
                        isSelected: viewModel.selectedMood == mood
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.selectMood(mood)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Tag Selector Section (Grouped)
    private var tagSelectorSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("今天做了什么？（可选）")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                // 已选标签数量
                if !viewModel.selectedTags.isEmpty {
                    Text("\(viewModel.selectedTags.count)个")
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#FF7F50"))
                        .cornerRadius(12)
                }
            }

            VStack(spacing: 12) {
                ForEach(Array(tagGroups.keys.sorted()), id: \.self) { group in
                    GroupedTagRow(
                        groupName: group,
                        tags: tagGroups[group] ?? [],
                        selectedTags: viewModel.selectedTags,
                        isExpanded: expandedGroups.contains(group)
                    ) { tag in
                        viewModel.toggleTag(tag)
                    } onToggleExpand: {
                        withAnimation(.spring(response: 0.3)) {
                            if expandedGroups.contains(group) {
                                expandedGroups.remove(group)
                            } else {
                                expandedGroups.insert(group)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Note Input Section (Improved)
    private var noteInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("想说点什么？（可选）")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)

            ZStack(alignment: .topLeading) {
                // 自动扩展的文本编辑器
                TextEditor(text: $viewModel.note)
                    .font(.system(size: 15))
                    .frame(minHeight: 100, maxHeight: 200)
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                    .onChange(of: viewModel.note) { newValue in
                        if newValue.count > 500 {
                            viewModel.note = String(newValue.prefix(500))
                        }
                    }

                if viewModel.note.isEmpty {
                    Text("写下你的感受、回忆或想说的话…")
                        .font(.system(size: 15))
                        .foregroundColor(Color.gray.opacity(0.5))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false)
                }

                // 字数统计
                Text("\(viewModel.note.count)/500")
                    .font(.system(size: 12))
                    .foregroundColor(Color.gray.opacity(0.6))
                    .padding(8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        }
    }

    // MARK: - Image Picker Section
    private var imagePickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("添加图片（可选）")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)

            ImagePickerView(selectedImages: $viewModel.selectedImages, maxImages: 9)
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // 主要按钮 - 记录心情
            Button(action: {
                // 点击动效
                withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                    buttonScale = 0.95
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        buttonScale = 1.0
                    }
                }

                Task {
                    await viewModel.submitMood()
                }
            }) {
                HStack(spacing: 8) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 16))
                        Text("记录心情")
                            .font(.system(size: 17, weight: .semibold))
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    LinearGradient(
                        colors: viewModel.canSubmit ? [
                            Color(hex: "#FF9966"),
                            Color(hex: "#FF7F50")
                        ] : [
                            Color(hex: "#FF9966").opacity(0.5),
                            Color(hex: "#FF7F50").opacity(0.5)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(14)
                .shadow(
                    color: viewModel.canSubmit ? Color(hex: "#FF7F50").opacity(0.4) : .clear,
                    radius: 12,
                    x: 0,
                    y: 6
                )
                .scaleEffect(buttonScale)
            }
            .disabled(!viewModel.canSubmit)

            // 次要按钮 - 清空所有
            if viewModel.hasAnyInput {
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.clearAll()
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                        Text("清空所有")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(Color(hex: "#FF7F50"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(hex: "#FF7F50").opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - Helper Methods
    private func applyTemplate(_ template: (mood: MoodType, tags: [String], name: String)) {
        withAnimation(.spring(response: 0.3)) {
            viewModel.selectMood(template.mood)
            viewModel.selectedTags = Set(template.tags)
        }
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

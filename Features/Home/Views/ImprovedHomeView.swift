//
//  ImprovedHomeView.swift
//  MoodApp
//
//  优化版心情记录页面
//  Created on 2026/1/17.
//

import SwiftUI

struct ImprovedHomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    // 改为 Set<String> 支持多个分组同时展开，默认全部展开
    @State private var expandedGroups: Set<String> = ["工作学习", "生活娱乐", "情感社交", "其他"]
    @State private var showQuickTemplates = false
    @State private var buttonScale: CGFloat = 1.0
    // DEPRECATED: Local state for old string-based tag system (this file needs migration)
    @State private var localSelectedTags: Set<String> = []
    // DEPRECATED: Local state for old MoodType system (this file needs migration)
    @State private var localSelectedMood: MoodType?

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
                    improvedGreetingSection

                    // 快捷模板（可展开）
                    if showQuickTemplates {
                        quickTemplatesSection
                    }

                    // 心情选择区域 - 2×3布局
                    improvedMoodSelectorSection

                    // 分组标签选择区域
                    groupedTagSelectorSection

                    // 改进的备注输入区域
                    improvedNoteInputSection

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

                // 操作按钮区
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
            SuccessSheet(consecutiveDays: viewModel.consecutiveDays, aiResponse: viewModel.aiResponse) {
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

    // MARK: - Improved Greeting Section
    private var improvedGreetingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("今天心情怎么样？")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)

                    // 优化的日期显示 - 加大字号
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

    // MARK: - Improved Mood Selector (2×3 Grid)
    private var improvedMoodSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 2×3网格布局
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(MoodType.allCases, id: \.self) { mood in
                    ImprovedMoodButton(
                        mood: mood,
                        isSelected: localSelectedMood == mood
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            localSelectedMood = mood
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Grouped Tag Selector Section
    private var groupedTagSelectorSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("今天做了什么？（可选）")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)

                Spacer()

                // 已选标签数量
                if !localSelectedTags.isEmpty {
                    Text("\(localSelectedTags.count)个")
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
                        selectedTags: localSelectedTags,
                        isExpanded: expandedGroups.contains(group)
                    ) { tag in
                        toggleLocalTag(tag)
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

    // MARK: - Improved Note Input Section
    private var improvedNoteInputSection: some View {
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
                    .onChange(of: viewModel.note) { oldValue, newValue in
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
    // DEPRECATED: This file uses old MoodType enum, needs migration to MoodConfig
    private func applyTemplate(_ template: (mood: MoodType, tags: [String], name: String)) {
        // TODO: Migrate to use MoodConfig instead of MoodType
        // withAnimation(.spring(response: 0.3)) {
        //     viewModel.selectMood(template.mood)
        //     viewModel.selectedTags = Set(template.tags)
        // }
    }

    // Local tag toggle for old string-based system
    private func toggleLocalTag(_ tag: String) {
        if localSelectedTags.contains(tag) {
            localSelectedTags.remove(tag)
        } else {
            localSelectedTags.insert(tag)
        }
    }
}

// MARK: - Improved Mood Button
struct ImprovedMoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            action()
        }) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.system(size: 36))

                Text(mood.name)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : AppColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 90)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color(hex: "#FF7F50") : Color.white)
                    .shadow(
                        color: isSelected ? Color(hex: "#FF7F50").opacity(0.3) : Color.black.opacity(0.05),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: isSelected ? 4 : 2
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            withAnimation(.spring(response: 0.3)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Grouped Tag Row
struct GroupedTagRow: View {
    let groupName: String
    let tags: [String]
    let selectedTags: Set<String>
    let isExpanded: Bool
    let onTagTap: (String) -> Void
    let onToggleExpand: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 分组头部
            Button(action: onToggleExpand) {
                HStack {
                    Image(systemName: groupIcon)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#FF7F50"))

                    Text(groupName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)

                    Spacer()

                    // 选中数量
                    let selectedCount = tags.filter { selectedTags.contains($0) }.count
                    if selectedCount > 0 {
                        Text("\(selectedCount)")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: "#FF7F50"))
                            .cornerRadius(8)
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.white)
                .cornerRadius(10)
            }

            // 标签列表（展开时显示）
            if isExpanded {
                FlowLayout(spacing: 8) {
                    ForEach(tags, id: \.self) { tag in
                        TagChipButton(
                            text: tag,
                            isSelected: selectedTags.contains(tag)
                        ) {
                            onTagTap(tag)
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private var groupIcon: String {
        switch groupName {
        case "工作学习": return "briefcase.fill"
        case "生活娱乐": return "gamecontroller.fill"
        case "情感社交": return "heart.fill"
        default: return "star.fill"
        }
    }
}

// MARK: - Tag Chip Button
struct TagChipButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(text)
                    .font(.system(size: 13))
                    .foregroundColor(isSelected ? .white : AppColors.textPrimary)

                if isSelected {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color(hex: "#FF7F50") : Color.gray.opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Quick Template Card
struct QuickTemplateCard: View {
    let emoji: String
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(emoji)
                    .font(.system(size: 28))

                Text(name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.textPrimary)
            }
            .frame(width: 80, height: 80)
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

#Preview {
    ImprovedHomeView()
}

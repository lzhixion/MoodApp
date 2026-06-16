//
//  HomeView.swift
//  MoodApp
//
//  Updated - 简洁渐进式记录
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var expandedCategoryIds: Set<Int> = []
    @State private var showTagPicker = false
    @State private var showNoteInput = false
    @State private var showImagePicker = false

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: AppSpacing.xxxl) {
                    headerCard
                    moodSection
                    quickActionsBar
                    expandableContent
                }
                .padding(.horizontal, AppSpacing.pageMargin)
                .padding(.top, AppSpacing.xxl)
                .padding(.bottom, 130)
            }
            .background(AppColors.background)

            submitButton
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadConfigs()
            expandedCategoryIds = Set(viewModel.tagCategories.map { $0.id })
        }
        .sheet(isPresented: $viewModel.showSuccess) {
            SuccessSheet(
                consecutiveDays: viewModel.consecutiveDays,
                aiResponse: viewModel.aiResponse
            ) { viewModel.showSuccess = false }
                .presentationDetents([.medium])
        }
        .alert("提示", isPresented: $viewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Header
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.greetingText)
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .foregroundColor(AppColors.textPrimary)
                        .lineSpacing(6)

                    if let subtitle = viewModel.greetingSubtitle {
                        Text(subtitle)
                            .font(AppFonts.subtitle())
                            .foregroundColor(AppColors.textSecondary)
                    }

                    Text(viewModel.currentDateText)
                        .font(AppFonts.tiny())
                        .foregroundColor(AppColors.textLight)
                        .padding(.top, 2)
                }
                Spacer()

                if viewModel.consecutiveDays > 0 {
                    streakBadge
                }
            }

            if let snippet = viewModel.greetingInsightSnippet {
                insightSnippet(snippet)
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.xl)
                .fill(Color(.systemBackground))
                .shadow(color: AppShadow.low.color, radius: AppShadow.low.radius, y: AppShadow.low.y)
        )
    }

    private var streakBadge: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.1))
                    .frame(width: 48, height: 48)
                Image(systemName: "flame.fill")
                    .font(.system(size: 22))
                    .foregroundColor(AppColors.primary)
            }
            Text("\(viewModel.consecutiveDays) 天")
                .font(AppFonts.tiny())
                .foregroundColor(AppColors.primary)
        }
    }

    private func insightSnippet(_ snippet: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkle")
                .font(.system(size: 12))
                .foregroundColor(AppColors.accentPurple.opacity(0.7))
            Text(snippet)
                .font(.system(size: 13, design: .serif))
                .foregroundColor(AppColors.accentPurple.opacity(0.85))
                .lineSpacing(4)
                .lineLimit(2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.accentPurple.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .stroke(AppColors.accentPurple.opacity(0.08), lineWidth: 1)
                )
        )
        .padding(.top, 8)
    }

    // MARK: - Mood Section
    private var moodSection: some View {
        VStack(spacing: AppSpacing.md) {
            if viewModel.isLoadingConfigs {
                HStack { Spacer(); ProgressView(); Spacer() }.padding()
            } else {
                let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 2)
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(viewModel.allMoodConfigs) { config in
                        WarmMoodButton(
                            moodConfig: config,
                            isSelected: viewModel.selectedMood?.id == config.id
                        ) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                viewModel.selectMood(config)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Quick Actions Bar
    private var quickActionsBar: some View {
        HStack(spacing: AppSpacing.md) {
            QuickActionChip(
                icon: "tag",
                label: "标签",
                badge: viewModel.selectedTags.isEmpty ? nil : "\(viewModel.selectedTags.count)",
                isActive: showTagPicker
            ) {
                withAnimation(.spring(response: 0.3)) {
                    showTagPicker.toggle()
                    if showTagPicker { showNoteInput = false; showImagePicker = false }
                }
            }

            QuickActionChip(
                icon: "text.alignleft",
                label: "备注",
                badge: viewModel.note.isEmpty ? nil : "•",
                isActive: showNoteInput
            ) {
                withAnimation(.spring(response: 0.3)) {
                    showNoteInput.toggle()
                    if showNoteInput { showTagPicker = false; showImagePicker = false }
                }
            }

            QuickActionChip(
                icon: "photo.on.rectangle",
                label: "图片",
                badge: viewModel.selectedImages.isEmpty ? nil : "\(viewModel.selectedImages.count)",
                isActive: showImagePicker
            ) {
                withAnimation(.spring(response: 0.3)) {
                    showImagePicker.toggle()
                    if showImagePicker { showTagPicker = false; showNoteInput = false }
                }
            }
        }
    }

    // MARK: - Expandable Content
    @ViewBuilder
    private var expandableContent: some View {
        if showTagPicker {
            tagPickerContent
                .transition(.move(edge: .top).combined(with: .opacity))
        }

        if showNoteInput {
            noteInputContent
                .transition(.move(edge: .top).combined(with: .opacity))
        }

        if showImagePicker {
            imagePickerContent
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    // MARK: - Tag Picker
    private var tagPickerContent: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            if viewModel.tagCategories.isEmpty {
                Text("暂无标签配置")
                    .font(AppFonts.caption())
                    .foregroundColor(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.tagCategories) { category in
                    WarmTagGroup(
                        category: category,
                        selectedTagIds: viewModel.selectedTags,
                        isExpanded: expandedCategoryIds.contains(category.id)
                    ) { tagId in
                        viewModel.toggleTag(tagId)
                    } onToggle: {
                        withAnimation(.spring(response: 0.3)) {
                            if expandedCategoryIds.contains(category.id) {
                                expandedCategoryIds.remove(category.id)
                            } else {
                                expandedCategoryIds.insert(category.id)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Note Input
    private var noteInputContent: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $viewModel.note)
                .font(.system(size: 16))
                .frame(minHeight: 100, maxHeight: 160)
                .padding(AppSpacing.md)
                .scrollContentBackground(.hidden)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))

            if viewModel.note.isEmpty {
                Text("写下你的感受…")
                    .font(.system(size: 16))
                    .foregroundColor(AppColors.textLight)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.vertical, AppSpacing.xl)
                    .allowsHitTesting(false)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("\(viewModel.note.count)/500")
                        .font(AppFonts.small())
                        .foregroundColor(viewModel.note.count > 450 ? AppColors.primary : AppColors.textLight)
                        .padding(12)
                }
            }
        }
        .onChange(of: viewModel.note) { newValue in
            if newValue.count > 500 { viewModel.note = String(newValue.prefix(500)) }
        }
    }

    // MARK: - Image Picker
    private var imagePickerContent: some View {
        ImagePickerView(selectedImages: $viewModel.selectedImages, maxImages: 9)
    }

    // MARK: - Submit Button
    private var submitButton: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [Color.clear, AppColors.background],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 24)

            Button {
                Task { await viewModel.submitMood() }
            } label: {
                HStack(spacing: 10) {
                    if viewModel.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 18))
                        Text("记录此刻")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .fill(
                            LinearGradient(
                                colors: viewModel.canSubmit
                                    ? [AppColors.primary, AppColors.primaryDark]
                                    : [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                )
                .shadow(
                    color: viewModel.canSubmit ? AppColors.primary.opacity(0.35) : .clear,
                    radius: 16, y: 8
                )
            }
            .disabled(!viewModel.canSubmit)
            .buttonStyle(WarmPrimaryButtonStyle(isLoading: viewModel.isLoading))
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.bottom, AppSpacing.xxl)
        .background(AppColors.background)
    }
}

// MARK: - Quick Action Chip
struct QuickActionChip: View {
    let icon: String
    let label: String
    let badge: String?
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(label)
                    .font(.system(size: 14, weight: .medium, design: .rounded))

                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.primary)
                        .clipShape(Capsule())
                }
            }
            .foregroundColor(isActive ? AppColors.primary : AppColors.textSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(isActive ? AppColors.primary.opacity(0.08) : Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .stroke(isActive ? AppColors.primary.opacity(0.3) : AppColors.divider, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Warm Mood Button
struct WarmMoodButton: View {
    let moodConfig: MoodConfig
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if moodConfig.iconType == .sfSymbol {
                    Image(systemName: moodConfig.icon)
                        .font(.system(size: 34))
                        .foregroundColor(isSelected ? .white : moodConfig.colorValue)
                } else {
                    Text(moodConfig.icon)
                        .font(.system(size: 38))
                }

                Text(moodConfig.name)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? .white : AppColors.textPrimary)

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 22)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(isSelected ? moodConfig.colorValue : Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(isSelected ? Color.clear : Color.gray.opacity(0.12), lineWidth: 1)
            )
            .shadow(
                color: isSelected ? moodConfig.colorValue.opacity(0.25) : AppShadow.low.color,
                radius: isSelected ? 12 : AppShadow.low.radius,
                y: isSelected ? 4 : AppShadow.low.y
            )
        }
        .buttonStyle(WarmPrimaryButtonStyle())
    }
}

// MARK: - Warm Tag Group
struct WarmTagGroup: View {
    let category: TagCategory
    let selectedTagIds: Set<Int>
    let isExpanded: Bool
    let onTagTap: (Int) -> Void
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onToggle) {
                HStack(spacing: 8) {
                    if let icon = category.icon {
                        Image(systemName: icon)
                            .font(.system(size: 15))
                            .foregroundColor(category.colorValue ?? AppColors.primary)
                    }
                    Text(category.name)
                        .font(AppFonts.caption().weight(.semibold))
                        .foregroundColor(AppColors.textPrimary)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppColors.textLight)
                }
            }

            if isExpanded {
                FlowLayout(spacing: 10) {
                    ForEach(category.tags) { tag in
                        WarmTagChip(
                            tag: tag,
                            isSelected: selectedTagIds.contains(tag.id),
                            categoryColor: category.colorValue
                        ) { onTagTap(tag.id) }
                    }
                }
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
    }
}

// MARK: - Warm Tag Chip
struct WarmTagChip: View {
    let tag: TagConfig
    let isSelected: Bool
    let categoryColor: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon = tag.icon {
                    Image(systemName: icon)
                        .font(.system(size: 13))
                }
                Text(tag.name)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
            }
            .foregroundColor(isSelected ? .white : AppColors.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected
                          ? (categoryColor ?? AppColors.primary)
                          : Color(.systemGray6))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Success Sheet
struct SuccessSheet: View {
    let consecutiveDays: Int
    let aiResponse: String?
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.huge) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppColors.moodCalm.opacity(0.15))
                    .frame(width: 110, height: 110)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 52))
                    .foregroundColor(AppColors.moodCalmDeep)
            }

            VStack(spacing: AppSpacing.sm) {
                Text("记录成功！")
                    .font(AppFonts.title())
                Text("连续记录第 \(consecutiveDays) 天")
                    .font(AppFonts.bodyRounded())
                    .foregroundColor(AppColors.textSecondary)
            }

            if let response = aiResponse, !response.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.accentPurple)
                        Text("AI 回应")
                            .font(AppFonts.small())
                            .foregroundColor(AppColors.accentPurple)
                    }
                    Text(response)
                        .font(AppFonts.caption())
                        .foregroundColor(AppColors.textPrimary)
                        .lineSpacing(5)
                }
                .padding(AppSpacing.lg)
                .background(AppColors.accentPurple.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
                .padding(.horizontal, AppSpacing.pageMargin)
            }

            Spacer()

            Button(action: onDismiss) {
                Text("好的")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(RoundedRectangle(cornerRadius: AppRadius.lg).fill(AppColors.primary))
            }
            .padding(.horizontal, AppSpacing.pageMargin)
            .padding(.bottom, 32)
        }
    }
}

#Preview {
    HomeView()
}
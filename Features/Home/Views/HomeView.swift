//
//  HomeView.swift
//  MoodApp
//
//  Updated - 简洁渐进式记录 · 四列心情 + 平铺辅助区
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var expandedCategoryIds: Set<Int> = []

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.sectionSpacing) {
                    headerCard
                    moodSection
                    noteInputContent
                    tagPickerContent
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
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.greetingText)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color(hex: "#333333"))

            Spacer().frame(height: 8)

            Text(viewModel.greetingSubtitle ?? viewModel.defaultGuideQuote)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Color(hex: "#555555"))
                .lineSpacing(4)

            Spacer().frame(height: 12)

            HStack(spacing: 0) {
                Text(viewModel.currentDateText)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#444444"))

                if viewModel.consecutiveDays > 0 {
                    Text(" · ")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#444444"))

                    Image(systemName: "flame.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#FF7D40"))

                    Text(" \(viewModel.consecutiveDays) 天")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#444444"))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    // MARK: - Mood Section (4 per row)
    private var moodSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("今天心情怎么样？")
                .font(AppFonts.caption())
                .foregroundColor(AppColors.textSecondary)

            if viewModel.isLoadingConfigs {
                HStack { Spacer(); ProgressView(); Spacer() }.padding()
            } else {
                let columns = Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md), count: 4)
                LazyVGrid(columns: columns, spacing: AppSpacing.md) {
                    ForEach(viewModel.allMoodConfigs) { config in
                        CompactMoodButton(
                            moodConfig: config,
                            isSelected: viewModel.selectedMood?.id == config.id
                        ) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                viewModel.selectMood(config)
                            }
                        }
                        .accessibilityLabel(config.name)
                        .accessibilityHint("心情选项，双击选择")
                        .accessibilityAddTraits(viewModel.selectedMood?.id == config.id ? [.isSelected] : [])
                    }
                }
            }
        }
    }

    // MARK: - Tag Picker (平铺)
    private var tagPickerContent: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: 6) {
                Image(systemName: "tag")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.primary)
                Text("选择标签")
                    .font(AppFonts.caption().weight(.semibold))
                    .foregroundColor(AppColors.textPrimary)

                if !viewModel.selectedTags.isEmpty {
                    Text("\(viewModel.selectedTags.count)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.primary)
                        .clipShape(Capsule())
                }
            }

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

    // MARK: - Note Input (心情语录)
    private var noteInputContent: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: 6) {
                Image(systemName: "text.quote")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.primary)
                Text("心情语录")
                    .font(AppFonts.caption().weight(.semibold))
                    .foregroundColor(AppColors.textPrimary)
            }

            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.note)
                    .font(.system(size: 16))
                    .frame(minHeight: 100, maxHeight: 160)
                    .padding(AppSpacing.md)
                    .scrollContentBackground(.hidden)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))

                if viewModel.note.isEmpty {
                    Text("今天有什么想说的？记录下此刻的心情…")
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
            .accessibilityLabel("记录心情")
            .accessibilityHint(viewModel.canSubmit ? "双击提交当前心情记录" : "请先选择心情")
        }
        .padding(.horizontal, AppSpacing.pageMargin)
        .padding(.bottom, AppSpacing.xxl)
        .background(AppColors.background)
    }
}

// MARK: - Compact Mood Button (四列布局)
struct CompactMoodButton: View {
    let moodConfig: MoodConfig
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if moodConfig.iconType == .sfSymbol {
                    Image(systemName: moodConfig.icon)
                        .font(.system(size: 28))
                        .foregroundColor(isSelected ? .white : moodConfig.colorValue)
                } else {
                    Text(moodConfig.icon)
                        .font(.system(size: 32))
                }

                Text(moodConfig.name)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium, design: .rounded))
                    .foregroundColor(isSelected ? .white : AppColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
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

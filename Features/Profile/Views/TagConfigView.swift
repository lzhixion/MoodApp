//
//  TagConfigView.swift
//  MoodApp
//
//  Created on 2026/1/18.
//

import SwiftUI

struct TagConfigView: View {
    @StateObject private var viewModel = TagConfigViewModel()
    @State private var showAddTagSheet = false
    @State private var showAddCategorySheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 分类标签
                categoriesSection

                // 未分类标签
                uncategorizedSection

                // 提示信息
                infoSection
            }
            .padding()
        }
        .navigationTitle("自定义标签")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        showAddTagSheet = true
                    }) {
                        Label("添加标签", systemImage: "tag.fill")
                    }

                    Button(action: {
                        showAddCategorySheet = true
                    }) {
                        Label("添加分类", systemImage: "folder.fill")
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .sheet(isPresented: $showAddTagSheet) {
            AddTagConfigSheet(viewModel: viewModel, categories: viewModel.categories)
        }
        .sheet(isPresented: $showAddCategorySheet) {
            AddTagCategorySheet(viewModel: viewModel)
        }
        .task {
            await viewModel.loadTagConfigs()
        }
        .alert("错误", isPresented: $viewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "操作失败")
        }
    }

    // MARK: - Categories Section
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(viewModel.categories) { category in
                CategorySection(category: category, viewModel: viewModel)
            }
        }
    }

    // MARK: - Uncategorized Section
    private var uncategorizedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !viewModel.uncategorizedTags.isEmpty {
                Text("未分类标签")
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)

                VStack(spacing: 8) {
                    ForEach(viewModel.uncategorizedTags) { tag in
                        TagConfigRow(tag: tag, categoryColor: nil, viewModel: viewModel)
                    }
                }
            }
        }
    }

    // MARK: - Info Section
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.accentWarmYellow)
                Text("使用说明")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("• 每个用户最多创建20个自定义标签")
                Text("• 可以创建分类来组织标签")
                Text("• 系统标签不可修改或删除")
                Text("• 自定义标签可以移动到不同分类")
            }
            .font(.system(size: 12))
            .foregroundColor(AppColors.textSecondary)
        }
        .padding(AppSpacing.cardInnerPadding)
        .background(AppColors.divider.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
    }
}

// MARK: - Category Section
struct CategorySection: View {
    let category: TagCategory
    @ObservedObject var viewModel: TagConfigViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 分类标题
            HStack {
                if let icon = category.icon {
                    Image(systemName: icon)
                        .foregroundColor(category.color.map { Color(hex: $0) } ?? AppColors.primary)
                }
                Text(category.name)
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                Text(category.isSystem ? "系统" : "自定义")
                    .font(.system(size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(category.isSystem ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                    .foregroundColor(category.isSystem ? .blue : .green)
                    .cornerRadius(4)
            }

            // 标签列表
            if category.tags.isEmpty {
                Text("暂无标签")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 8) {
                    ForEach(category.tags) { tag in
                        TagConfigRow(tag: tag, categoryColor: category.color.map { Color(hex: $0) }, viewModel: viewModel)
                    }
                }
            }

            Divider()
        }
    }
}

// MARK: - Tag Config Row
struct TagConfigRow: View {
    let tag: TagConfig
    let categoryColor: Color?
    @ObservedObject var viewModel: TagConfigViewModel

    var body: some View {
        HStack(spacing: 12) {
            // 图标
            if let icon = tag.icon {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(categoryColor ?? AppColors.primary)
                    .frame(width: 36, height: 36)
                    .background((categoryColor ?? AppColors.primary).opacity(0.2))
                    .cornerRadius(8)
            }

            // 名称
            Text(tag.name)
                .font(.system(size: 15))
                .foregroundColor(AppColors.textPrimary)

            Spacer()

            // 系统/自定义标签
            Text(tag.isSystem ? "系统" : "自定义")
                .font(.system(size: 11))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(tag.isSystem ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                .foregroundColor(tag.isSystem ? .blue : .green)
                .cornerRadius(4)

            // 删除按钮（仅自定义标签）
            if !tag.isSystem {
                Button(action: {
                    Task {
                        await viewModel.deleteTagConfig(id: tag.id)
                    }
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.md)
    }
}

// MARK: - Add Tag Config Sheet
struct AddTagConfigSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: TagConfigViewModel
    let categories: [TagCategory]

    @State private var name = ""
    @State private var selectedIcon = "tag.fill"
    @State private var selectedCategoryId: Int?

    // 常用SF Symbol图标
    private let iconOptions = [
        "tag.fill", "briefcase.fill", "book.fill", "gamecontroller.fill",
        "heart.fill", "figure.walk", "bed.double.fill", "fork.knife",
        "film.fill", "music.note", "airplane", "shopping.cart.fill"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("标签名称") {
                    TextField("请输入标签名称", text: $name)
                }

                Section("图标") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 12) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button(action: {
                                selectedIcon = icon
                            }) {
                                Image(systemName: icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(selectedIcon == icon ? AppColors.primary : .gray)
                                    .frame(width: 50, height: 50)
                                    .background(selectedIcon == icon ? AppColors.primary.opacity(0.2) : Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }

                Section("所属分类") {
                    Picker("分类", selection: $selectedCategoryId) {
                        Text("无分类").tag(nil as Int?)
                        ForEach(categories) { category in
                            Text(category.name).tag(category.id as Int?)
                        }
                    }
                }
            }
            .navigationTitle("添加标签")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            let success = await viewModel.createTagConfig(
                                name: name,
                                icon: selectedIcon,
                                categoryId: selectedCategoryId
                            )
                            if success {
                                dismiss()
                            }
                        }
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

// MARK: - Add Tag Category Sheet
struct AddTagCategorySheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: TagConfigViewModel

    @State private var name = ""
    @State private var selectedIcon = "folder.fill"
    @State private var color = "#FF9F43"

    private let iconOptions = [
        "folder.fill", "book.fill", "gamecontroller.fill", "heart.fill",
        "figure.walk", "briefcase.fill", "house.fill", "star.fill"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("分类名称") {
                    TextField("请输入分类名称", text: $name)
                }

                Section("图标") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 12) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button(action: {
                                selectedIcon = icon
                            }) {
                                Image(systemName: icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(selectedIcon == icon ? Color(hex: color) : .gray)
                                    .frame(width: 50, height: 50)
                                    .background(selectedIcon == icon ? Color(hex: color).opacity(0.2) : Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }

                Section("颜色") {
                    TextField("十六进制颜色（如 #FF5733）", text: $color)
                        .autocapitalization(.allCharacters)
                }
            }
            .navigationTitle("添加分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            let success = await viewModel.createCategory(
                                name: name,
                                icon: selectedIcon,
                                color: color
                            )
                            if success {
                                dismiss()
                            }
                        }
                    }
                    .disabled(name.isEmpty || !color.hasPrefix("#"))
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TagConfigView()
    }
}

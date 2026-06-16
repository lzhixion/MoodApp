//
//  MoodConfigView.swift
//  MoodApp
//
//  Created on 2026/1/18.
//

import SwiftUI

struct MoodConfigView: View {
    @StateObject private var viewModel = MoodConfigViewModel()
    @State private var showAddSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 系统心情
                systemMoodsSection

                // 自定义心情
                customMoodsSection

                // 提示信息
                infoSection
            }
            .padding()
        }
        .navigationTitle("自定义心情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddSheet = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddMoodConfigSheet(viewModel: viewModel)
        }
        .task {
            await viewModel.loadMoodConfigs()
        }
        .alert("错误", isPresented: $viewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "操作失败")
        }
    }

    // MARK: - System Moods Section
    private var systemMoodsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("系统心情")
                .font(AppFonts.headline())
                .foregroundColor(AppColors.textPrimary)

            VStack(spacing: 8) {
                ForEach(viewModel.systemMoods) { mood in
                    MoodConfigRow(mood: mood, isEditable: false)
                }
            }
        }
    }

    // MARK: - Custom Moods Section
    private var customMoodsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("自定义心情（最多10个）")
                .font(AppFonts.headline())
                .foregroundColor(AppColors.textPrimary)

            if viewModel.customMoods.isEmpty {
                Text("还没有自定义心情，点击右上角 + 添加")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            } else {
                VStack(spacing: 8) {
                    ForEach(viewModel.customMoods) { mood in
                        MoodConfigRow(mood: mood, isEditable: true) {
                            Task {
                                await viewModel.deleteMoodConfig(id: mood.id)
                            }
                        }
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
                Text("• 系统心情不可修改或删除")
                Text("• 每个用户最多创建10个自定义心情")
                Text("• 心情分值1-5，分值越高代表心情越好")
                Text("• 颜色使用十六进制格式（如 #FF5733）")
            }
            .font(.system(size: 12))
            .foregroundColor(AppColors.textSecondary)
        }
        .padding(AppSpacing.cardInnerPadding)
        .background(AppColors.divider.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
    }
}

// MARK: - Mood Config Row
struct MoodConfigRow: View {
    let mood: MoodConfig
    let isEditable: Bool
    var onDelete: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            // 图标
            Image(systemName: mood.icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: mood.color))
                .frame(width: 40, height: 40)
                .background(Color(hex: mood.color).opacity(0.2))
                .cornerRadius(8)

            // 名称和分值
            VStack(alignment: .leading, spacing: 4) {
                Text(mood.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppColors.textPrimary)

                Text("分值: \(mood.score)")
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            // 系统/自定义标签
            Text(mood.isSystem ? "系统" : "自定义")
                .font(.system(size: 12))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(mood.isSystem ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                .foregroundColor(mood.isSystem ? .blue : .green)
                .cornerRadius(4)

            // 删除按钮
            if isEditable, let onDelete = onDelete {
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .padding(AppSpacing.cardInnerPadding)
        .warmCard(cornerRadius: AppRadius.md)
    }
}

// MARK: - Add Mood Config Sheet
struct AddMoodConfigSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: MoodConfigViewModel

    @State private var name = ""
    @State private var selectedIcon = "face.smiling"
    @State private var color = "#FFD93D"
    @State private var score = 5

    // 常用SF Symbol图标
    private let iconOptions = [
        "face.smiling", "face.dashed", "cloud.sun", "sun.max", "moon.stars",
        "heart.fill", "star.fill", "sparkles", "bolt.fill", "flame.fill"
    ]

    private let scoreRange = 1...5

    var body: some View {
        NavigationStack {
            Form {
                Section("心情名称") {
                    TextField("请输入心情名称", text: $name)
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

                Section("心情分值") {
                    Picker("分值", selection: $score) {
                        ForEach(scoreRange, id: \.self) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Text("分值说明：1=难过，2=低落，3=一般，4=平静，5=开心")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("添加自定义心情")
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
                            let success = await viewModel.createMoodConfig(
                                name: name,
                                icon: selectedIcon,
                                color: color,
                                score: score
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
        MoodConfigView()
    }
}

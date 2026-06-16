//
//  MoodDetailView.swift
//  MoodApp
//
//  心情详情页
//

import SwiftUI
import Combine

struct MoodDetailView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: MoodDetailViewModel
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var showImageViewer = false
    @State private var selectedImageIndex = 0

    init(record: MoodRecord) {
        _viewModel = StateObject(wrappedValue: MoodDetailViewModel(record: record))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 中央情绪区 - 带背景色
                    moodSection

                    // 下方内容区 - 卡片样式
                    VStack(spacing: 12) {
                        // 记录时间卡片（放在最上面）
                        timeSection

                        // 活动标签卡片
                        tagsSection

                        // 备注卡片
                        noteSection

                        // 图片卡片（九宫格）
                        if viewModel.record.hasImages {
                            imagesSection
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)
            }
            .background(AppColors.background)
            .navigationTitle("心情详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16))
                            Text("关闭")
                                .font(.system(size: 16))
                        }
                        .foregroundColor(AppColors.textPrimary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showEditSheet = true
                        } label: {
                            Image(systemName: "pencil")
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "#FF7F50"))
                        }

                        Button {
                            showDeleteAlert = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 18))
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .sheet(isPresented: $showEditSheet) {
                MoodEditSheet(record: viewModel.record) { updatedRecord in
                    viewModel.record = updatedRecord
                    dismiss()
                }
            }
            .alert("确认删除", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    Task {
                        await viewModel.deleteRecord()
                        dismiss()
                    }
                }
            } message: {
                Text("删除后将无法恢复，确定要删除这条记录吗？")
            }
            .alert("错误", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "操作失败")
            }
            .fullScreenCover(isPresented: $showImageViewer) {
                if let images = viewModel.record.images {
                    ImageViewer(imageUrls: images, initialIndex: selectedImageIndex)
                }
            }
        }
    }

    // 情绪描述映射
    private func moodDescription(for moodType: MoodType) -> String {
        switch moodType {
        case .happy:
            return "感到快乐、兴奋、充满活力……"
        case .calm:
            return "感到平和、放松、宁静……"
        case .neutral:
            return "感到一般、平淡、无波澜……"
        case .low:
            return "感到疲惫、压抑、不想说话……"
        case .sad:
            return "感到难过、沮丧、失落……"
        }
    }

    // 情绪背景色映射
    private func moodBackgroundColor(for moodType: MoodType) -> Color {
        switch moodType {
        case .happy:
            return Color(hex: "#FFF4E6")      // 浅黄色
        case .calm:
            return Color(hex: "#E8F5E9")      // 浅绿色
        case .neutral:
            return Color(hex: "#F5F5F5")      // 浅灰色
        case .low:
            return Color(hex: "#F3E5F5")      // 浅紫色
        case .sad:
            return Color(hex: "#E3F2FD")      // 浅蓝色
        }
    }

    // MARK: - Mood Section
    private var moodSection: some View {
        VStack(spacing: 16) {
            // 大emoji
            Text(viewModel.record.moodType.emoji)
                .font(.system(size: 100))

            // 情绪名称
            Text(viewModel.record.moodType.name)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(AppColors.textPrimary)

            // 情绪描述
            Text(moodDescription(for: viewModel.record.moodType))
                .font(.system(size: 15))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
        .background(moodBackgroundColor(for: viewModel.record.moodType))
    }

    // MARK: - Tags Section
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题加粗
            Text("活动标签")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.textPrimary)

            if let tags = viewModel.record.tags, !tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(tags, id: \.self) { tag in
                        Text(tag)
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            } else {
                Text("暂无标签")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textLight)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Note Section
    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题加粗
            Text("备注")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.textPrimary)

            if let note = viewModel.record.note, !note.isEmpty {
                Text(note)
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.textPrimary)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("暂无备注")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textLight)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Images Section
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题加粗
            Text("图片")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.textPrimary)

            // 九宫格布局（3列）
            let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
            let images = viewModel.record.images ?? []

            // 计算每个图片的尺寸：(屏幕宽度 - 左右边距40 - 卡片padding 32 - grid间距16) / 3
            let imageSize = (UIScreen.main.bounds.width - 40 - 32 - 16) / 3

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(images.enumerated()), id: \.offset) { index, imageUrl in
                    Button {
                        selectedImageIndex = index
                        showImageViewer = true
                    } label: {
                        CachedAsyncImage(url: imageUrl)
                            .aspectRatio(1, contentMode: .fill)
                            .frame(width: imageSize, height: imageSize)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Time Section
    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题加粗
            Text("记录时间")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppColors.textPrimary)

            // 合并为一行，使用中文日期+图标
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#FF7F50"))

                Text(formatChineseDate(viewModel.record.recordDate))
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textPrimary)

                Text("｜")
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textSecondary)

                Image(systemName: "clock")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#FF7F50"))

                Text(viewModel.record.formattedTime)
                    .font(.system(size: 14))
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
    }

    // 格式化中文日期
    private func formatChineseDate(_ dateString: String) -> String {
        guard let date = dateString.toDate() else {
            return dateString
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: date)
    }
}

// MARK: - Edit Sheet
struct MoodEditSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: MoodEditViewModel
    let onSave: (MoodRecord) -> Void

    init(record: MoodRecord, onSave: @escaping (MoodRecord) -> Void) {
        _viewModel = StateObject(wrappedValue: MoodEditViewModel(record: record))
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // 心情选择
                    moodSelectionSection

                    Divider()

                    // 标签选择
                    tagSelectionSection

                    Divider()

                    // 备注编辑
                    noteEditSection
                }
                .padding(AppSpacing.pageMargin)
            }
            .background(AppColors.background)
            .navigationTitle("编辑记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        Task {
                            await viewModel.saveChanges { updatedRecord in
                                onSave(updatedRecord)
                                dismiss()
                            }
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .overlay {
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .alert("错误", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "保存失败")
            }
        }
        .task {
            await viewModel.loadTags()
        }
    }

    private var moodSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选择心情")
                .font(AppFonts.body())
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)

            FlowLayout(spacing: 12) {
                ForEach(MoodType.allCases, id: \.self) { mood in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            viewModel.selectedMood = mood
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(mood.emoji)
                                .font(.system(size: 32))
                            Text(mood.name)
                                .font(AppFonts.caption())
                                .foregroundColor(viewModel.selectedMood == mood ? AppColors.textPrimary : AppColors.textSecondary)
                        }
                        .frame(width: 70, height: 65)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(viewModel.selectedMood == mood ? AppColors.moodColor(for: mood.rawValue).opacity(0.2) : Color.white)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(viewModel.selectedMood == mood ? AppColors.moodColor(for: mood.rawValue) : AppColors.divider, lineWidth: viewModel.selectedMood == mood ? 2 : 1)
                        )
                    }
                }
            }
        }
    }

    private var tagSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("活动标签")
                .font(AppFonts.body())
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)

            if !viewModel.allTags.isEmpty {
                FlowLayout(spacing: 10) {
                    ForEach(viewModel.allTags) { tag in
                        Button {
                            viewModel.toggleTag(tag.name)
                        } label: {
                            HStack(spacing: 6) {
                                if let icon = tag.icon {
                                    Text(icon)
                                        .font(.system(size: 14))
                                }
                                Text(tag.name)
                                    .font(AppFonts.caption())
                            }
                            .foregroundColor(viewModel.selectedTags.contains(tag.name) ? .white : AppColors.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(viewModel.selectedTags.contains(tag.name) ? AppColors.primary : Color.white)
                            )
                            .overlay(
                                Capsule()
                                    .stroke(viewModel.selectedTags.contains(tag.name) ? AppColors.primary : AppColors.divider, lineWidth: 1)
                            )
                        }
                    }
                }
            } else {
                ProgressView()
            }
        }
    }

    private var noteEditSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("备注")
                .font(AppFonts.body())
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)

            TextEditor(text: $viewModel.editedNote)
                .font(AppFonts.body())
                .frame(height: 100)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppColors.divider, lineWidth: 1)
                )
        }
    }
}

// MARK: - View Model
@MainActor
class MoodDetailViewModel: ObservableObject {
    @Published var record: MoodRecord
    @Published var showError = false
    @Published var errorMessage: String?

    init(record: MoodRecord) {
        self.record = record
    }

    func deleteRecord() async {
        do {
            let _: APIResponse<String> = try await NetworkManager.shared.request(
                endpoint: .deleteMood(record.id)
            )

            ToastManager.shared.success("删除成功")

        } catch let error as APIError {
            errorMessage = error.errorDescription
            showError = true
        } catch {
            errorMessage = "删除失败"
            showError = true
        }
    }
}

// MARK: - Edit View Model
@MainActor
class MoodEditViewModel: ObservableObject {
    @Published var selectedMood: MoodType
    @Published var selectedTags: Set<String>
    @Published var editedNote: String
    @Published var allTags: [Tag] = []
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage: String?

    private let recordId: Int

    init(record: MoodRecord) {
        self.recordId = record.id
        self.selectedMood = record.moodType
        self.selectedTags = Set(record.tags ?? [])
        self.editedNote = record.note ?? ""
    }

    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    func loadTags() async {
        do {
            let response: APIResponse<[Tag]> = try await NetworkManager.shared.request(endpoint: .tags)
            if let tags = response.data {
                self.allTags = tags
            }
        } catch {
            print("Failed to load tags: \(error)")
        }
    }

    func saveChanges(completion: @escaping (MoodRecord) -> Void) async {
        isLoading = true

        do {
            let request = CreateMoodRequest(
                mood: selectedMood.rawValue,
                tags: selectedTags.isEmpty ? nil : Array(selectedTags),
                note: editedNote.isEmpty ? nil : editedNote,
                images: nil
            )

            let response: APIResponse<MoodRecord> = try await NetworkManager.shared.request(
                endpoint: .updateMood(recordId),
                body: request
            )

            if let updatedRecord = response.data {
                ToastManager.shared.success("修改成功")
                completion(updatedRecord)
            }

        } catch let error as APIError {
            errorMessage = error.errorDescription
            showError = true
        } catch {
            errorMessage = "修改失败"
            showError = true
        }

        isLoading = false
    }
}

#Preview {
    MoodDetailView(record: MoodRecord(
        id: 1,
        mood: 5,
        tags: ["工作", "学习"],
        note: "今天心情不错，完成了很多工作",
        images: nil,
        recordDate: "2026-01-17",
        recordTime: "14:30:00",
        consecutiveDays: 5,
        moodConfig: nil,
        tagConfigs: nil
    ))
}

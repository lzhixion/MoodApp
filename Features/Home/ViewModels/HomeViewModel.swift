//
//  HomeViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import SwiftUI
import UIKit
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedMood: MoodConfig?  // 改为 MoodConfig
    @Published var selectedTags: Set<Int> = []  // 改为 Set<Int> 存储 tag config IDs
    @Published var note: String = ""
    @Published var selectedImages: [UIImage] = []

    // 新增：配置数据
    @Published var moodConfigs: [MoodConfig] = []
    @Published var tagCategories: [TagCategory] = []
    @Published var uncategorizedTags: [TagConfig] = []

    // 向后兼容：保留 tags 供旧代码使用
    @Published var tags: [Tag] = []
    @Published var isLoading: Bool = false
    @Published var showSuccess: Bool = false
    @Published var consecutiveDays: Int = 0
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    @Published var isLoadingConfigs: Bool = false  // 新增：配置加载状态
    @Published var aiResponse: String?
    @Published var showAiResponse = false
    @Published var aiGreeting: DailyGreeting?

    // MARK: - Computed Properties
    var greetingText: String {
        aiGreeting?.greeting ?? staticGreeting
    }

    var greetingSubtitle: String? {
        aiGreeting?.subtitle
    }

    private var staticGreeting: String {
        let weekdaySymbols = ["", "周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        let weekday = Calendar.current.component(.weekday, from: Date())
        let weekdayName = weekdaySymbols[safe: weekday] ?? ""
        let hour = Calendar.current.component(.hour, from: Date())

        switch hour {
        case 6..<12: return "\(weekdayName)早安"
        case 12..<14: return "\(weekdayName)午安"
        case 14..<18: return "\(weekdayName)下午好"
        case 18..<22: return "\(weekdayName)晚安"
        default: return "夜深了，好梦"
        }
    }

    var defaultGuideQuote: String {
        let quotes = [
            "去发现一片会微笑的叶子吧",
            "今天会有好事发生",
            "每个情绪都值得被记录",
            "深呼吸，放轻松",
            "你比自己想象的更强大",
            "不完美也是生活的一部分",
            "给自己一个拥抱吧",
            "今天，做自己的光",
            "让心慢下来",
            "感谢今天的自己",
        ]
        return quotes.randomElement() ?? "今天会有好事发生"
    }

    var currentDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: Date())
    }

    var canSubmit: Bool {
        selectedMood != nil && !isLoading
    }

    var noteCharacterCount: String {
        "\(note.count)/30"
    }

    var hasAnyInput: Bool {
        selectedMood != nil || !selectedTags.isEmpty || !note.isEmpty || !selectedImages.isEmpty
    }

    // 所有心情配置（系统+用户自定义）
    var allMoodConfigs: [MoodConfig] {
        moodConfigs.sorted { $0.sortOrder < $1.sortOrder }
    }

    // MARK: - Private Properties
    private let moodService = MoodService.shared
    private let configService = ConfigService.shared  // 新增
    private let imageUploadService = ImageUploadService.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    init() {
        setupConfigUpdateListener()
    }

    // MARK: - Methods

    /// 监听配置更新通知
    private func setupConfigUpdateListener() {
        NotificationCenter.default.publisher(for: .configsUpdated)
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.loadConfigs()
                }
            }
            .store(in: &cancellables)
    }

    /// 加载心情和标签配置
    func loadConfigs() async {
        isLoadingConfigs = true
        print("🔄 [HomeViewModel] 开始加载配置...")
        do {
            // 并行加载心情配置和标签配置
            async let moodConfigsTask = configService.getMoodConfigs()
            async let tagConfigsTask = configService.getTagConfigs()

            let moodResponse = try await moodConfigsTask
            let tagResponse = try await tagConfigsTask

            print("✅ [HomeViewModel] 加载成功 - 系统心情: \(moodResponse.system.count)个, 自定义心情: \(moodResponse.custom.count)个")
            print("✅ [HomeViewModel] 加载成功 - 标签分类: \(tagResponse.categories.count)个, 未分类标签: \(tagResponse.uncategorized.count)个")

            // 打印自定义心情详情
            if !moodResponse.custom.isEmpty {
                print("📝 [HomeViewModel] 自定义心情列表:")
                for mood in moodResponse.custom {
                    print("   - ID:\(mood.id) 名称:\(mood.name) 图标:\(mood.icon) 分值:\(mood.score)")
                }
            }

            // 合并系统和自定义心情
            moodConfigs = moodResponse.system + moodResponse.custom
            print("✅ [HomeViewModel] 合并后总计: \(moodConfigs.count)个心情配置")

            // 分类和标签
            tagCategories = tagResponse.categories
            uncategorizedTags = tagResponse.uncategorized

        } catch {
            // 如果加载失败，使用默认配置
            moodConfigs = defaultMoodConfigs
            tagCategories = defaultTagCategories
            print("❌ [HomeViewModel] 加载配置失败: \(error.localizedDescription)")
            if let apiError = error as? APIError {
                print("❌ [HomeViewModel] API错误详情: \(apiError.errorDescription ?? "未知错误")")
            }
        }
        isLoadingConfigs = false
        print("🏁 [HomeViewModel] 配置加载完成")

        // AI 个性化问候独立加载，不阻塞心情按钮（首次加载后缓存，不退出APP不重复请求）
        if aiGreeting == nil {
            aiGreeting = await AiService.shared.fetchDailyGreeting()
        }
    }

    /// 向后兼容：保留 loadTags 方法
    @available(*, deprecated, message: "使用 loadConfigs() 代替")
    func loadTags() async {
        await loadConfigs()
    }

    func selectMood(_ mood: MoodConfig) {
        // 触发震动反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if selectedMood?.id == mood.id {
                selectedMood = nil
            } else {
                selectedMood = mood
            }
        }
    }

    func toggleTag(_ tagId: Int) {
        if selectedTags.contains(tagId) {
            selectedTags.remove(tagId)
        } else {
            selectedTags.insert(tagId)
        }
    }

    // 为了向后兼容，保留字符串版本的 toggleTag
    func toggleTag(_ tagName: String) {
        // 尝试从 tagCategories 中找到匹配的标签
        for category in tagCategories {
            if let tag = category.tags.first(where: { $0.name == tagName }) {
                toggleTag(tag.id)
                return
            }
        }
        // 如果没找到，检查 uncategorizedTags
        if let tag = uncategorizedTags.first(where: { $0.name == tagName }) {
            toggleTag(tag.id)
        }
    }

    func submitMood() async {
        guard let mood = selectedMood else { return }

        isLoading = true

        // 触发触觉反馈
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.prepare()

        do {
            // 将 tag IDs 转换为 tag names（向后兼容）
            let tagNames = getTagNames(from: selectedTags)
            let tagsArray = tagNames.isEmpty ? nil : tagNames
            let noteText = note.isEmpty ? nil : note

            // 上传图片（如果有）
            var imageUrls: [String]? = nil
            if !selectedImages.isEmpty {
                print("📸 [HomeViewModel] Uploading \(selectedImages.count) images...")
                imageUrls = try await imageUploadService.uploadImages(selectedImages)
                print("✅ [HomeViewModel] Images uploaded successfully: \(imageUrls?.count ?? 0) URLs")
            }

            let record = try await moodService.createRecord(
                mood: mood.score,  // 使用 score 而不是 config ID
                tags: tagsArray,
                note: noteText,
                images: imageUrls
            )

            consecutiveDays = record.consecutiveDays ?? 1

            // 成功反馈
            notificationFeedback.notificationOccurred(.success)
            ToastManager.shared.success("记录成功")

            // 调用 AI 分析（静默降级，不影响主流程）
            if let aiResult = await AiService.shared.analyzeMood(
                mood: mood.score,
                note: noteText ?? "",
                tags: tagsArray ?? [],
                recordTime: ISO8601DateFormatter().string(from: Date())
            ), aiResult.error == nil, aiResult.skipped == nil {
                aiResponse = aiResult.response
            }

            showSuccess = true

            // 延迟重置表单，让用户看到反馈
            try? await Task.sleep(nanoseconds: 500_000_000)
            resetForm()

        } catch let error as APIError {
            errorMessage = error.localizedDescription
            notificationFeedback.notificationOccurred(.error)
            ToastManager.shared.error(errorMessage ?? "记录失败")
            showError = true
        } catch {
            errorMessage = "记录失败，请重试"
            notificationFeedback.notificationOccurred(.error)
            ToastManager.shared.error(errorMessage ?? "记录失败")
            showError = true
        }

        isLoading = false
    }

    /// 将 tag IDs 转换为 tag names（向后兼容）
    private func getTagNames(from tagIds: Set<Int>) -> [String] {
        var names: [String] = []
        for category in tagCategories {
            for tag in category.tags where tagIds.contains(tag.id) {
                names.append(tag.name)
            }
        }
        for tag in uncategorizedTags where tagIds.contains(tag.id) {
            names.append(tag.name)
        }
        return names
    }

    func resetForm() {
        selectedMood = nil
        selectedTags.removeAll()
        note = ""
        selectedImages.removeAll()  // 清空图片
    }

    func clearAll() {
        // 触发震动反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()

        resetForm()
    }

    // MARK: - Default Configs

    /// 默认心情配置（离线fallback）
    private var defaultMoodConfigs: [MoodConfig] {
        [
            MoodConfig(id: 1, name: "难过", icon: "cloud.heavyrain.fill", iconType: .sfSymbol, color: "#5C7AEA", score: 1, isSystem: true, sortOrder: 5),
            MoodConfig(id: 2, name: "低落", icon: "cloud.rain.fill", iconType: .sfSymbol, color: "#9B89B3", score: 2, isSystem: true, sortOrder: 4),
            MoodConfig(id: 3, name: "一般", icon: "minus.circle.fill", iconType: .sfSymbol, color: "#B8B8B8", score: 3, isSystem: true, sortOrder: 3),
            MoodConfig(id: 4, name: "平静", icon: "leaf.fill", iconType: .sfSymbol, color: "#6BCB77", score: 4, isSystem: true, sortOrder: 2),
            MoodConfig(id: 5, name: "开心", icon: "face.smiling", iconType: .sfSymbol, color: "#FFD93D", score: 5, isSystem: true, sortOrder: 1)
        ]
    }

    /// 默认标签分类（离线fallback）
    private var defaultTagCategories: [TagCategory] {
        [
            TagCategory(
                id: 1,
                name: "工作学习",
                icon: "book.fill",
                color: "#FF9F43",
                tags: [
                    TagConfig(id: 1, name: "工作", icon: "briefcase.fill", categoryId: 1, isSystem: true, sortOrder: 1),
                    TagConfig(id: 2, name: "学习", icon: "book.fill", categoryId: 1, isSystem: true, sortOrder: 2),
                    TagConfig(id: 3, name: "阅读", icon: "text.book.closed.fill", categoryId: 1, isSystem: true, sortOrder: 3),
                    TagConfig(id: 4, name: "会议", icon: "person.3.fill", categoryId: 1, isSystem: true, sortOrder: 4)
                ],
                isSystem: true,
                sortOrder: 1
            ),
            TagCategory(
                id: 2,
                name: "生活娱乐",
                icon: "gamecontroller.fill",
                color: "#74B9FF",
                tags: [
                    TagConfig(id: 5, name: "美食", icon: "fork.knife", categoryId: 2, isSystem: true, sortOrder: 5),
                    TagConfig(id: 6, name: "电影", icon: "film.fill", categoryId: 2, isSystem: true, sortOrder: 6),
                    TagConfig(id: 7, name: "游戏", icon: "gamecontroller.fill", categoryId: 2, isSystem: true, sortOrder: 7),
                    TagConfig(id: 8, name: "音乐", icon: "music.note", categoryId: 2, isSystem: true, sortOrder: 8),
                    TagConfig(id: 9, name: "旅行", icon: "airplane", categoryId: 2, isSystem: true, sortOrder: 9)
                ],
                isSystem: true,
                sortOrder: 2
            ),
            TagCategory(
                id: 3,
                name: "情感社交",
                icon: "heart.fill",
                color: "#FF6B9D",
                tags: [
                    TagConfig(id: 10, name: "恋爱", icon: "heart.fill", categoryId: 3, isSystem: true, sortOrder: 10),
                    TagConfig(id: 11, name: "家人", icon: "house.fill", categoryId: 3, isSystem: true, sortOrder: 11),
                    TagConfig(id: 12, name: "朋友", icon: "person.2.fill", categoryId: 3, isSystem: true, sortOrder: 12)
                ],
                isSystem: true,
                sortOrder: 3
            ),
            TagCategory(
                id: 4,
                name: "健康运动",
                icon: "figure.walk",
                color: "#6BCB77",
                tags: [
                    TagConfig(id: 13, name: "运动", icon: "figure.run", categoryId: 4, isSystem: true, sortOrder: 13),
                    TagConfig(id: 14, name: "睡眠", icon: "bed.double.fill", categoryId: 4, isSystem: true, sortOrder: 14),
                    TagConfig(id: 15, name: "冥想", icon: "sparkles", categoryId: 4, isSystem: true, sortOrder: 15)
                ],
                isSystem: true,
                sortOrder: 4
            )
        ]
    }

    // MARK: - Deprecated

    /// 向后兼容：保留默认标签
    @available(*, deprecated, message: "使用 defaultTagCategories 代替")
    private var defaultTags: [Tag] {
        [
            Tag(id: 1, name: "工作", icon: "briefcase.fill", category: nil, sortOrder: 1, isActive: true),
            Tag(id: 2, name: "休息", icon: "bed.double.fill", category: nil, sortOrder: 2, isActive: true),
            Tag(id: 3, name: "运动", icon: "figure.run", category: nil, sortOrder: 3, isActive: true),
            Tag(id: 4, name: "聚餐", icon: "fork.knife", category: nil, sortOrder: 4, isActive: true),
            Tag(id: 5, name: "约会", icon: "heart.fill", category: nil, sortOrder: 5, isActive: true),
            Tag(id: 6, name: "加班", icon: "moon.stars.fill", category: nil, sortOrder: 6, isActive: true),
            Tag(id: 7, name: "旅行", icon: "airplane", category: nil, sortOrder: 7, isActive: true),
            Tag(id: 8, name: "学习", icon: "book.fill", category: nil, sortOrder: 8, isActive: true),
            Tag(id: 9, name: "购物", icon: "cart.fill", category: nil, sortOrder: 9, isActive: true),
            Tag(id: 10, name: "家人", icon: "house.fill", category: nil, sortOrder: 10, isActive: true),
            Tag(id: 11, name: "朋友", icon: "person.2.fill", category: nil, sortOrder: 11, isActive: true),
            Tag(id: 12, name: "独处", icon: "figure.mind.and.body", category: nil, sortOrder: 12, isActive: true)
        ]
    }
}

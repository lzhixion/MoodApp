//
//  HomeViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedMood: MoodType?
    @Published var selectedTags: Set<String> = []
    @Published var note: String = ""
    @Published var tags: [Tag] = []
    @Published var isLoading: Bool = false
    @Published var showSuccess: Bool = false
    @Published var consecutiveDays: Int = 0
    @Published var errorMessage: String?
    @Published var showError: Bool = false

    // MARK: - Computed Properties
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

    // MARK: - Private Properties
    private let moodService = MoodService.shared
    private var autoSubmitTask: Task<Void, Never>?

    // MARK: - Methods

    func loadTags() async {
        do {
            tags = try await moodService.getTags()
        } catch {
            // 使用默认标签
            tags = defaultTags
        }
    }

    func selectMood(_ mood: MoodType) {
        // 取消之前的自动提交任务
        autoSubmitTask?.cancel()

        // 触发震动反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            selectedMood = mood
        }

        // 3秒后自动提交
        autoSubmitTask = Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if !Task.isCancelled && selectedMood != nil {
                await submitMood()
            }
        }
    }

    func toggleTag(_ tag: String) {
        // 取消自动提交
        autoSubmitTask?.cancel()

        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    func submitMood() async {
        guard let mood = selectedMood else { return }

        // 取消自动提交
        autoSubmitTask?.cancel()

        isLoading = true

        do {
            let tagsArray = selectedTags.isEmpty ? nil : Array(selectedTags)
            let noteText = note.isEmpty ? nil : note

            let record = try await moodService.createRecord(
                mood: mood.rawValue,
                tags: tagsArray,
                note: noteText
            )

            consecutiveDays = record.consecutiveDays ?? 1
            showSuccess = true

            // 重置表单
            resetForm()

        } catch let error as APIError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "记录失败，请重试"
            showError = true
        }

        isLoading = false
    }

    func resetForm() {
        selectedMood = nil
        selectedTags.removeAll()
        note = ""
    }

    // MARK: - Default Tags
    private var defaultTags: [Tag] {
        [
            Tag(id: 1, name: "工作", icon: "💼", category: nil, sortOrder: 1, isActive: true),
            Tag(id: 2, name: "休息", icon: "🛋️", category: nil, sortOrder: 2, isActive: true),
            Tag(id: 3, name: "运动", icon: "🏃", category: nil, sortOrder: 3, isActive: true),
            Tag(id: 4, name: "聚餐", icon: "🍽️", category: nil, sortOrder: 4, isActive: true),
            Tag(id: 5, name: "约会", icon: "❤️", category: nil, sortOrder: 5, isActive: true),
            Tag(id: 6, name: "加班", icon: "🌙", category: nil, sortOrder: 6, isActive: true),
            Tag(id: 7, name: "旅行", icon: "✈️", category: nil, sortOrder: 7, isActive: true),
            Tag(id: 8, name: "学习", icon: "📚", category: nil, sortOrder: 8, isActive: true),
            Tag(id: 9, name: "购物", icon: "🛒", category: nil, sortOrder: 9, isActive: true),
            Tag(id: 10, name: "家人", icon: "👨‍👩‍👧", category: nil, sortOrder: 10, isActive: true),
            Tag(id: 11, name: "朋友", icon: "👥", category: nil, sortOrder: 11, isActive: true),
            Tag(id: 12, name: "独处", icon: "🧘", category: nil, sortOrder: 12, isActive: true)
        ]
    }
}

//
//  TagConfigViewModel.swift
//  MoodApp
//
//  Created on 2026/1/18.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class TagConfigViewModel: ObservableObject {
    @Published var categories: [TagCategory] = []
    @Published var uncategorizedTags: [TagConfig] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    private let configService = ConfigService.shared

    func loadTagConfigs() async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await configService.getTagConfigs()
            categories = response.categories
            uncategorizedTags = response.uncategorized
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }

        isLoading = false
    }

    func createTagConfig(
        name: String,
        icon: String,
        categoryId: Int?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let newTag = try await configService.createTagConfig(
                name: name,
                icon: icon,
                categoryId: categoryId
            )

            // 添加到对应的分类或未分类列表
            if let categoryId = categoryId,
               let index = categories.firstIndex(where: { $0.id == categoryId }) {
                categories[index].tags.append(newTag)
            } else {
                uncategorizedTags.append(newTag)
            }

            ToastManager.shared.success("标签创建成功")
            // 通知其他页面配置已更新
            NotificationCenter.default.post(name: .configsUpdated, object: nil)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        }
    }

    func updateTagConfig(
        id: Int,
        name: String?,
        icon: String?,
        categoryId: Int?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let updatedTag = try await configService.updateTagConfig(
                id: id,
                name: name,
                icon: icon,
                categoryId: categoryId
            )

            // 从旧位置移除
            for i in 0..<categories.count {
                if let tagIndex = categories[i].tags.firstIndex(where: { $0.id == id }) {
                    categories[i].tags.remove(at: tagIndex)
                    break
                }
            }
            uncategorizedTags.removeAll { $0.id == id }

            // 添加到新位置
            if let categoryId = updatedTag.categoryId,
               let index = categories.firstIndex(where: { $0.id == categoryId }) {
                categories[index].tags.append(updatedTag)
            } else {
                uncategorizedTags.append(updatedTag)
            }

            ToastManager.shared.success("标签更新成功")
            // 通知其他页面配置已更新
            NotificationCenter.default.post(name: .configsUpdated, object: nil)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        }
    }

    func deleteTagConfig(id: Int) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            try await configService.deleteTagConfig(id: id)

            // 从所有位置移除
            for i in 0..<categories.count {
                categories[i].tags.removeAll { $0.id == id }
            }
            uncategorizedTags.removeAll { $0.id == id }

            ToastManager.shared.success("标签删除成功")
            // 通知其他页面配置已更新
            NotificationCenter.default.post(name: .configsUpdated, object: nil)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        }
    }

    func createCategory(name: String, icon: String, color: String) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let newCategory = try await configService.createTagCategory(
                name: name,
                icon: icon,
                color: color
            )
            categories.append(newCategory)
            ToastManager.shared.success("分类创建成功")
            // 通知其他页面配置已更新
            NotificationCenter.default.post(name: .configsUpdated, object: nil)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        }
    }
}

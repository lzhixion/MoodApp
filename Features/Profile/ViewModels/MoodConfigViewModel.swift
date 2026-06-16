//
//  MoodConfigViewModel.swift
//  MoodApp
//
//  Created on 2026/1/18.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class MoodConfigViewModel: ObservableObject {
    @Published var systemMoods: [MoodConfig] = []
    @Published var customMoods: [MoodConfig] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false

    private let configService = ConfigService.shared

    func loadMoodConfigs() async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await configService.getMoodConfigs()
            systemMoods = response.system
            customMoods = response.custom
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }

        isLoading = false
    }

    func createMoodConfig(
        name: String,
        icon: String,
        color: String,
        score: Int
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let newMood = try await configService.createMoodConfig(
                name: name,
                icon: icon,
                iconType: "sf_symbol",
                color: color,
                score: score
            )
            customMoods.append(newMood)
            ToastManager.shared.success("心情创建成功")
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

    func updateMoodConfig(
        id: Int,
        name: String?,
        icon: String?,
        color: String?,
        score: Int?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            let updatedMood = try await configService.updateMoodConfig(
                id: id,
                name: name,
                icon: icon,
                iconType: nil,
                color: color,
                score: score
            )

            if let index = customMoods.firstIndex(where: { $0.id == id }) {
                customMoods[index] = updatedMood
            }

            ToastManager.shared.success("心情更新成功")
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

    func deleteMoodConfig(id: Int) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            try await configService.deleteMoodConfig(id: id)
            customMoods.removeAll { $0.id == id }
            ToastManager.shared.success("心情删除成功")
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

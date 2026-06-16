//
//  ConfigService.swift
//  MoodApp
//
//  Created on 2026/1/18.
//

import Foundation

class ConfigService {
    static let shared = ConfigService()

    private init() {}

    // MARK: - Mood Configs

    /// 获取心情配置列表（包含系统预设和用户自定义）
    func getMoodConfigs() async throws -> MoodConfigResponse {
        let response: APIResponse<MoodConfigResponse> = try await NetworkManager.shared.request(
            endpoint: .moodConfigs
        )
        guard let configData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return configData
    }

    /// 创建自定义心情
    func createMoodConfig(name: String, icon: String, iconType: String, color: String, score: Int) async throws -> MoodConfig {
        let request = CreateMoodConfigRequest(
            name: name,
            icon: icon,
            iconType: iconType,
            color: color,
            score: score
        )

        let response: APIResponse<MoodConfig> = try await NetworkManager.shared.request(
            endpoint: .createMoodConfig,
            body: request
        )
        guard let moodConfig = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return moodConfig
    }

    /// 更新自定义心情
    func updateMoodConfig(id: Int, name: String?, icon: String?, iconType: String?, color: String?, score: Int?) async throws -> MoodConfig {
        let request = UpdateMoodConfigRequest(
            name: name,
            icon: icon,
            iconType: iconType,
            color: color,
            score: score
        )

        let response: APIResponse<MoodConfig> = try await NetworkManager.shared.request(
            endpoint: .updateMoodConfig(id),
            body: request
        )
        guard let moodConfig = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return moodConfig
    }

    /// 删除自定义心情
    func deleteMoodConfig(id: Int) async throws {
        let _: APIResponse<String> = try await NetworkManager.shared.request(
            endpoint: .deleteMoodConfig(id)
        )
    }

    // MARK: - Tag Configs

    /// 获取标签配置列表（包含分类和标签）
    func getTagConfigs() async throws -> TagConfigResponse {
        let response: APIResponse<TagConfigResponse> = try await NetworkManager.shared.request(
            endpoint: .tagConfigs
        )
        guard let configData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return configData
    }

    /// 创建自定义标签
    func createTagConfig(name: String, icon: String?, categoryId: Int?) async throws -> TagConfig {
        let request = CreateTagConfigRequest(
            name: name,
            icon: icon,
            categoryId: categoryId
        )

        let response: APIResponse<TagConfig> = try await NetworkManager.shared.request(
            endpoint: .createTagConfig,
            body: request
        )
        guard let tagConfig = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return tagConfig
    }

    /// 更新自定义标签
    func updateTagConfig(id: Int, name: String?, icon: String?, categoryId: Int?) async throws -> TagConfig {
        let request = UpdateTagConfigRequest(
            name: name,
            icon: icon,
            categoryId: categoryId
        )

        let response: APIResponse<TagConfig> = try await NetworkManager.shared.request(
            endpoint: .updateTagConfig(id),
            body: request
        )
        guard let tagConfig = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return tagConfig
    }

    /// 删除自定义标签
    func deleteTagConfig(id: Int) async throws {
        let _: APIResponse<String> = try await NetworkManager.shared.request(
            endpoint: .deleteTagConfig(id)
        )
    }

    // MARK: - Tag Categories

    /// 创建标签分类
    func createTagCategory(name: String, icon: String?, color: String?) async throws -> TagCategory {
        let request = CreateTagCategoryRequest(
            name: name,
            icon: icon,
            color: color
        )

        let response: APIResponse<TagCategory> = try await NetworkManager.shared.request(
            endpoint: .createTagCategory,
            body: request
        )
        guard let category = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return category
    }

    /// 更新标签分类
    func updateTagCategory(id: Int, name: String?, icon: String?, color: String?) async throws -> TagCategory {
        let request = UpdateTagCategoryRequest(
            name: name,
            icon: icon,
            color: color
        )

        let response: APIResponse<TagCategory> = try await NetworkManager.shared.request(
            endpoint: .updateTagCategory(id),
            body: request
        )
        guard let category = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return category
    }

    /// 删除标签分类
    func deleteTagCategory(id: Int) async throws {
        let _: APIResponse<String> = try await NetworkManager.shared.request(
            endpoint: .deleteTagCategory(id)
        )
    }

    // MARK: - Icons

    /// 获取SF Symbols图标列表
    func getIconsList() async throws -> IconsResponse {
        let response: APIResponse<IconsResponse> = try await NetworkManager.shared.request(
            endpoint: .iconsList
        )
        guard let iconsData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return iconsData
    }
}

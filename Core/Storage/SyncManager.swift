//
//  SyncManager.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation
import Network

// MARK: - Sync Manager
actor SyncManager {
    static let shared = SyncManager()

    private let database = OfflineDatabase.shared
    private nonisolated(unsafe) let moodService = MoodService.shared

    // 网络监控
    private let networkMonitor = NWPathMonitor()
    private var isNetworkAvailable = false

    // 同步状态
    private var isSyncing = false
    private nonisolated(unsafe) var syncTimer: Timer?

    // 同步配置
    private let autoSyncInterval: TimeInterval = 300  // 5分钟

    private init() {
        Task {
            await setupNetworkMonitoring()
            await startAutoSync()
        }
    }

    // MARK: - Network Monitoring

    private func setupNetworkMonitoring() async {
        let queue = DispatchQueue(label: "NetworkMonitor")

        networkMonitor.pathUpdateHandler = { [weak self] path in
            Task { [weak self] in
                await self?.handleNetworkChange(path.status == .satisfied)
            }
        }

        networkMonitor.start(queue: queue)
    }

    private func handleNetworkChange(_ isAvailable: Bool) {
        let wasAvailable = isNetworkAvailable
        isNetworkAvailable = isAvailable

        // 网络恢复时自动同步
        if !wasAvailable && isAvailable {
            Task {
                try? await performSync()
            }
        }
    }

    // MARK: - Auto Sync

    private func startAutoSync() {
        Task { @MainActor in
            syncTimer = Timer.scheduledTimer(withTimeInterval: autoSyncInterval, repeats: true) { [weak self] _ in
                Task {
                    try? await self?.performSync()
                }
            }
        }
    }

    func stopAutoSync() {
        Task { @MainActor in
            syncTimer?.invalidate()
            syncTimer = nil
        }
    }

    // MARK: - Manual Sync

    func sync() async throws {
        try await performSync()
    }

    // MARK: - Perform Sync

    private func performSync() async throws {
        // 检查网络
        guard isNetworkAvailable else {
            print("No network available, skipping sync")
            return
        }

        // 检查是否正在同步
        guard !isSyncing else {
            print("Sync already in progress")
            return
        }

        isSyncing = true
        defer { isSyncing = false }

        do {
            // 1. 上传本地待同步记录
            try await uploadPendingRecords()

            // 2. 删除服务器记录
            try await deleteServerRecords()

            // 3. 下载服务器记录
            try await downloadServerRecords()

            // 4. 更新最后同步时间
            await database.updateLastSyncDate()

            print("Sync completed successfully")
        } catch {
            print("Sync failed: \(error)")
            throw error
        }
    }

    // MARK: - Upload Pending Records

    private func uploadPendingRecords() async throws {
        let pendingRecords = await database.getPendingRecords()

        for record in pendingRecords {
            // 提取记录字段到本地变量
            let localId = record.id
            let mood = record.mood
            let tags = record.tags
            let note = record.note
            let imageUrls = record.images

            do {
                // 创建服务器记录
                let serverRecord = try await moodService.createRecord(
                    mood: mood,
                    tags: tags,
                    note: note,
                    images: imageUrls
                )

                // 标记为已同步
                await database.markAsSynced(localId: localId, serverId: serverRecord.id)
            } catch {
                // 标记同步失败
                await database.markAsFailed(localId: localId)
                print("Failed to upload record \(localId): \(error)")
            }
        }
    }

    // MARK: - Delete Server Records

    private func deleteServerRecords() async throws {
        let deletedRecords = await database.getDeletedPendingRecords()

        for record in deletedRecords {
            guard let serverId = record.serverId else {
                // 本地记录未同步过，直接硬删除
                await database.hardDelete(id: record.id)
                continue
            }

            do {
                // 删除服务器记录
                try await moodService.deleteRecord(id: serverId)

                // 硬删除本地记录
                await database.hardDelete(id: record.id)
            } catch {
                // 标记同步失败
                await database.markAsFailed(localId: record.id)
                print("Failed to delete server record \(serverId): \(error)")
            }
        }
    }

    // MARK: - Download Server Records

    private func downloadServerRecords() async throws {
        // 获取最后同步时间
        let lastSyncDate = await database.getLastSyncDate()

        // 构建搜索请求
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let request: SearchMoodRequest
        if let lastSync = lastSyncDate {
            // 增量同步：只获取上次同步后的记录
            request = SearchMoodRequest(
                page: 1,
                pageSize: 100,
                startDate: dateFormatter.string(from: lastSync),
                endDate: nil,
                mood: nil,
                tags: nil
            )
        } else {
            // 全量同步：获取所有记录
            request = SearchMoodRequest(
                page: 1,
                pageSize: 100,
                startDate: nil,
                endDate: nil,
                mood: nil,
                tags: nil
            )
        }

        do {
            // 下载服务器记录
            let pageResult = try await moodService.searchRecords(request: request)

            // 在非isolated上下文中处理记录
            let records = pageResult.records
            let hasNext = pageResult.hasNext
            let totalPages = pageResult.totalPages

            // 保存到本地数据库
            await database.saveServerRecords(records)

            // 如果还有更多页，继续下载
            if hasNext {
                try await downloadMorePages(currentPage: 1, totalPages: totalPages, startDate: request.startDate)
            }
        } catch {
            print("Failed to download server records: \(error)")
            throw error
        }
    }

    private func downloadMorePages(currentPage: Int, totalPages: Int, startDate: String?) async throws {
        for page in (currentPage + 1)...totalPages {
            let request = SearchMoodRequest(
                page: page,
                pageSize: 100,
                startDate: startDate,
                endDate: nil,
                mood: nil,
                tags: nil
            )

            let pageResult = try await moodService.searchRecords(request: request)
            let records = pageResult.records
            await database.saveServerRecords(records)
        }
    }

    // MARK: - Conflict Resolution

    // 冲突解决策略：服务器优先
    private func resolveConflict(local: LocalMoodRecord, server: MoodRecord) -> MoodRecord {
        // 简单策略：服务器数据优先
        return server
    }

    // MARK: - Status

    func getSyncStatus() async -> (isNetworkAvailable: Bool, pendingCount: Int, lastSyncDate: Date?) {
        let pendingCount = await database.getPendingCount()
        let lastSyncDate = await database.getLastSyncDate()
        return (isNetworkAvailable, pendingCount, lastSyncDate)
    }
}

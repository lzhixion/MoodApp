//
//  OfflineDatabase.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation

// MARK: - Sync Status
enum SyncStatus: String, Codable {
    case pending   // 待同步
    case synced    // 已同步
    case failed    // 同步失败
}

// MARK: - Local Mood Record
struct LocalMoodRecord: Codable, Identifiable, Sendable {
    let id: String  // 本地UUID
    var serverId: Int?  // 服务器ID
    var mood: Int
    var tags: [String]?
    var note: String?
    var images: [String]?
    var recordDate: String  // Changed to var to allow updates from server
    var recordTime: String  // Changed to var to allow updates from server
    var syncStatus: SyncStatus
    let createdAt: Date
    var updatedAt: Date
    var deletedAt: Date?  // 软删除标记

    var isDeleted: Bool {
        deletedAt != nil
    }
}

// MARK: - Offline Database
actor OfflineDatabase {
    static let shared = OfflineDatabase()

    private let userDefaults = UserDefaults.standard
    private let recordsKey = "offline_mood_records"
    private let lastSyncKey = "last_sync_date"

    private init() {}

    // MARK: - CRUD Operations

    // 创建记录
    func create(mood: Int, tags: [String]?, note: String?, images: [String]?) -> LocalMoodRecord {
        let now = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"

        let record = LocalMoodRecord(
            id: UUID().uuidString,
            serverId: nil,
            mood: mood,
            tags: tags,
            note: note,
            images: images,
            recordDate: dateFormatter.string(from: now),
            recordTime: timeFormatter.string(from: now),
            syncStatus: .pending,
            createdAt: now,
            updatedAt: now,
            deletedAt: nil
        )

        var records = loadRecords()
        records.append(record)
        saveRecords(records)

        return record
    }

    // 获取所有记录
    func getAllRecords(includeDeleted: Bool = false) -> [LocalMoodRecord] {
        let records = loadRecords()
        if includeDeleted {
            return records
        }
        return records.filter { !$0.isDeleted }
    }

    // 获取待同步记录
    func getPendingRecords() -> [LocalMoodRecord] {
        let records = loadRecords()
        return records.filter { $0.syncStatus == .pending && !$0.isDeleted }
    }

    // 获取已删除待同步记录
    func getDeletedPendingRecords() -> [LocalMoodRecord] {
        let records = loadRecords()
        return records.filter { $0.isDeleted && $0.syncStatus == .pending }
    }

    // 更新记录
    func update(id: String, mood: Int?, tags: [String]?, note: String?, images: [String]?) {
        var records = loadRecords()

        if let index = records.firstIndex(where: { $0.id == id }) {
            var record = records[index]
            if let mood = mood { record.mood = mood }
            if let tags = tags { record.tags = tags }
            if let note = note { record.note = note }
            if let images = images { record.images = images }
            record.updatedAt = Date()
            record.syncStatus = .pending

            records[index] = record
            saveRecords(records)
        }
    }

    // 软删除记录
    func delete(id: String) {
        var records = loadRecords()

        if let index = records.firstIndex(where: { $0.id == id }) {
            var record = records[index]
            record.deletedAt = Date()
            record.syncStatus = .pending

            records[index] = record
            saveRecords(records)
        }
    }

    // 硬删除记录（物理删除）
    func hardDelete(id: String) {
        var records = loadRecords()
        records.removeAll { $0.id == id }
        saveRecords(records)
    }

    // MARK: - Sync Operations

    // 标记为已同步
    func markAsSynced(localId: String, serverId: Int) {
        var records = loadRecords()

        if let index = records.firstIndex(where: { $0.id == localId }) {
            var record = records[index]
            record.serverId = serverId
            record.syncStatus = .synced

            records[index] = record
            saveRecords(records)
        }
    }

    // 标记同步失败
    func markAsFailed(localId: String) {
        var records = loadRecords()

        if let index = records.firstIndex(where: { $0.id == localId }) {
            var record = records[index]
            record.syncStatus = .failed

            records[index] = record
            saveRecords(records)
        }
    }

    // 保存服务器记录
    func saveServerRecord(_ moodRecord: MoodRecord) {
        var records = loadRecords()

        // 检查是否已存在
        if let index = records.firstIndex(where: { $0.serverId == moodRecord.id }) {
            // 更新现有记录
            var record = records[index]
            record.mood = moodRecord.mood
            record.tags = moodRecord.tags
            record.note = moodRecord.note
            record.images = moodRecord.images
            record.recordDate = moodRecord.recordDate
            record.recordTime = moodRecord.recordTime
            record.syncStatus = .synced
            record.updatedAt = Date()

            records[index] = record
        } else {
            // 创建新记录
            let record = LocalMoodRecord(
                id: UUID().uuidString,
                serverId: moodRecord.id,
                mood: moodRecord.mood,
                tags: moodRecord.tags,
                note: moodRecord.note,
                images: moodRecord.images,
                recordDate: moodRecord.recordDate,
                recordTime: moodRecord.recordTime,
                syncStatus: .synced,
                createdAt: Date(),
                updatedAt: Date(),
                deletedAt: nil
            )
            records.append(record)
        }

        saveRecords(records)
    }

    // 批量保存服务器记录
    nonisolated func saveServerRecords(_ moodRecords: [MoodRecord]) {
        Task {
            for record in moodRecords {
                await self.saveServerRecord(record)
            }
        }
    }

    // MARK: - Last Sync

    func getLastSyncDate() -> Date? {
        userDefaults.object(forKey: lastSyncKey) as? Date
    }

    func updateLastSyncDate() {
        userDefaults.set(Date(), forKey: lastSyncKey)
    }

    // MARK: - Clear

    func clearAllData() {
        saveRecords([])
        userDefaults.removeObject(forKey: lastSyncKey)
    }

    // MARK: - Private Helpers

    private func loadRecords() -> [LocalMoodRecord] {
        guard let data = userDefaults.data(forKey: recordsKey) else {
            return []
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([LocalMoodRecord].self, from: data)
        } catch {
            print("Failed to load records: \(error)")
            return []
        }
    }

    private func saveRecords(_ records: [LocalMoodRecord]) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(records)
            userDefaults.set(data, forKey: recordsKey)
        } catch {
            print("Failed to save records: \(error)")
        }
    }

    // MARK: - Statistics

    func getRecordCount() -> Int {
        getAllRecords().count
    }

    func getPendingCount() -> Int {
        getPendingRecords().count
    }
}

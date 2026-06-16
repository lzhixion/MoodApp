//
//  MoodService.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

class MoodService {
    static let shared = MoodService()

    private init() {}

    // MARK: - Create Mood Record
    func createRecord(mood: Int, tags: [String]?, note: String?, images: [String]? = nil) async throws -> MoodRecord {
        let request = CreateMoodRequest(mood: mood, tags: tags, note: note, images: images)
        let response: APIResponse<MoodRecord> = try await NetworkManager.shared.request(
            endpoint: .createMood,
            body: request
        )
        guard let record = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return record
    }

    // MARK: - Search Mood Records (with Pagination)
    func searchRecords(request: SearchMoodRequest) async throws -> PageResult<MoodRecord> {
        let response: APIResponse<PageResult<MoodRecord>> = try await NetworkManager.shared.request(
            endpoint: .searchMood(request)
        )
        guard let pageResult = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return pageResult
    }

    // MARK: - Delete Mood Record
    func deleteRecord(id: Int) async throws {
        let _: APIResponse<String> = try await NetworkManager.shared.request(
            endpoint: .deleteMood(id)
        )
    }

    // MARK: - Get Calendar Data
    func getCalendarData(year: Int, month: Int) async throws -> [CalendarDay] {
        let response: APIResponse<[CalendarDay]> = try await NetworkManager.shared.request(
            endpoint: .calendar(year: year, month: month)
        )
        return response.data ?? []
    }

    // MARK: - Get Day Detail
    func getDayDetail(date: String) async throws -> DayDetail {
        let response: APIResponse<DayDetail> = try await NetworkManager.shared.request(
            endpoint: .dayDetail(date: date)
        )
        guard let detail = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return detail
    }

    // MARK: - Get Tags (DEPRECATED - 使用ConfigService.getTagConfigs()代替)
    @available(*, deprecated, message: "使用ConfigService.getTagConfigs()代替")
    func getTags() async throws -> [Tag] {
        let response: APIResponse<[Tag]> = try await NetworkManager.shared.request(
            endpoint: .tags
        )
        return response.data ?? []
    }

    // MARK: - Get Stats Summary
    func getStatsSummary() async throws -> StatsSummary {
        let response: APIResponse<StatsSummary> = try await NetworkManager.shared.request(
            endpoint: .statsSummary
        )
        guard let summary = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return summary
    }
}

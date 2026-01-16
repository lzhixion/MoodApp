//
//  ReportService.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

class ReportService {
    static let shared = ReportService()

    private init() {}

    // MARK: - Get Weekly Report List
    func getWeeklyReportList() async throws -> [WeeklyReport] {
        let response: APIResponse<[WeeklyReport]> = try await NetworkManager.shared.request(
            endpoint: .weeklyReportList
        )
        return response.data ?? []
    }

    // MARK: - Get Weekly Report Detail
    func getWeeklyReportDetail(id: Int) async throws -> WeeklyReport {
        let response: APIResponse<WeeklyReport> = try await NetworkManager.shared.request(
            endpoint: .weeklyReportDetail(id)
        )
        guard let report = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return report
    }
}

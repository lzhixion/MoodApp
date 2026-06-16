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
            endpoint: .reportList
        )
        return response.data ?? []
    }

    // MARK: - Get Weekly Report Detail
    func getWeeklyReportDetail(id: Int) async throws -> WeeklyReport {
        let response: APIResponse<WeeklyReport> = try await NetworkManager.shared.request(
            endpoint: .reportDetail(id)
        )
        guard let report = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return report
    }

    // MARK: - Generate Weekly Report
    func generateWeeklyReport() async throws -> WeeklyReport {
        let response: APIResponse<WeeklyReport> = try await NetworkManager.shared.request(
            endpoint: .generateReport
        )
        guard let report = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return report
    }
}

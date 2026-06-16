//
//  ReportViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import Combine

@MainActor
class ReportViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var reports: [WeeklyReport] = []
    @Published var selectedReport: WeeklyReport?
    @Published var isLoading: Bool = false
    @Published var isLoadingDetail: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private Properties
    private let reportService = ReportService.shared

    // MARK: - Methods

    func loadReports() async {
        isLoading = true
        errorMessage = nil

        do {
            reports = try await reportService.getWeeklyReportList()
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "加载失败"
        }

        isLoading = false
    }

    func loadReportDetail(id: Int) async {
        isLoadingDetail = true

        do {
            selectedReport = try await reportService.getWeeklyReportDetail(id: id)
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "加载失败"
        }

        isLoadingDetail = false
    }

    func generateReport() async {
        isLoading = true
        errorMessage = nil

        do {
            let newReport = try await reportService.generateWeeklyReport()
            reports.insert(newReport, at: 0)
        } catch let error as APIError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = "生成失败，请稍后重试"
        }

        isLoading = false
    }
}

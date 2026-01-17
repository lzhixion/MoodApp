//
//  NetworkManager.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

// MARK: - API Error
enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case serverError(Int, String)
    case networkError(Error)
    case unauthorized
    case tokenExpired
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的请求地址"
        case .invalidResponse:
            return "服务器响应异常"
        case .decodingError:
            return "数据解析失败"
        case .serverError(_, let message):
            return message
        case .networkError:
            return "网络连接失败，请检查网络"
        case .unauthorized, .tokenExpired:
            return "登录已过期，请重新登录"
        case .unknown:
            return "未知错误"
        }
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

// MARK: - API Endpoint
enum APIEndpoint {
    // Auth
    case login
    case register
    case refreshToken
    case logout

    // User
    case userInfo
    case updateUserInfo

    // Mood
    case createMood
    case updateMood(Int)
    case deleteMood(Int)
    case moodDetail(Int)
    case searchMood(SearchMoodRequest)
    case uploadImage
    case calendar(year: Int, month: Int)
    case dayDetail(date: String)

    // Stats
    case statsSummary
    case advancedTrend(period: String)
    case advancedDetailed(startDate: String?, endDate: String?)
    case advancedHeatmap(year: Int)
    case advancedCompare(compareType: String)

    // Report
    case reportList
    case reportDetail(Int)

    // Ranking
    case ranking(type: String, page: Int, pageSize: Int)
    case myRank(type: String)
    case clearRankingCache

    // Base
    case tags

    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .register:
            return "/auth/register"
        case .refreshToken:
            return "/auth/refresh"
        case .logout:
            return "/auth/logout"
        case .userInfo, .updateUserInfo:
            return "/api/user/info"
        case .createMood:
            return "/api/mood"
        case .updateMood(let id):
            return "/api/mood/\(id)"
        case .deleteMood(let id):
            return "/api/mood/\(id)"
        case .moodDetail(let id):
            return "/api/mood/\(id)"
        case .searchMood(let request):
            var path = "/api/mood/search?page=\(request.page)&pageSize=\(request.pageSize)"
            if let startDate = request.startDate {
                path += "&startDate=\(startDate)"
            }
            if let endDate = request.endDate {
                path += "&endDate=\(endDate)"
            }
            if let mood = request.mood {
                path += "&mood=\(mood)"
            }
            if let tags = request.tags, !tags.isEmpty {
                path += "&tags=\(tags.joined(separator: ","))"
            }
            return path
        case .uploadImage:
            return "/api/mood/upload"
        case .calendar(let year, let month):
            return "/api/mood/calendar?year=\(year)&month=\(month)"
        case .dayDetail(let date):
            return "/api/mood/day?date=\(date)"
        case .statsSummary:
            return "/api/stats/summary"
        case .advancedTrend(let period):
            return "/api/stats/advanced/trend?period=\(period)"
        case .advancedDetailed(let startDate, let endDate):
            var path = "/api/stats/advanced/detailed"
            var params: [String] = []
            if let start = startDate {
                params.append("startDate=\(start)")
            }
            if let end = endDate {
                params.append("endDate=\(end)")
            }
            if !params.isEmpty {
                path += "?" + params.joined(separator: "&")
            }
            return path
        case .advancedHeatmap(let year):
            return "/api/stats/advanced/heatmap?year=\(year)"
        case .advancedCompare(let compareType):
            return "/api/stats/advanced/compare?compareType=\(compareType)"
        case .reportList:
            return "/api/report/list"
        case .reportDetail(let id):
            return "/api/report/\(id)"
        case .ranking(let type, let page, let pageSize):
            return "/api/ranking?type=\(type)&page=\(page)&pageSize=\(pageSize)"
        case .myRank(let type):
            return "/api/ranking/my-rank?type=\(type)"
        case .clearRankingCache:
            return "/api/ranking/clear-cache"
        case .tags:
            return "/api/tag/list"
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .login, .register, .refreshToken, .tags:
            return false
        default:
            return true
        }
    }

    var method: HTTPMethod {
        switch self {
        case .login, .register, .refreshToken, .createMood, .uploadImage, .clearRankingCache:
            return .post
        case .updateUserInfo, .updateMood:
            return .put
        case .deleteMood, .logout:
            return .delete
        default:
            return .get
        }
    }
}

// MARK: - Network Manager
actor NetworkManager {
    static let shared = NetworkManager()

    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        // 配置baseURL - 开发环境可改为本地地址
        #if DEBUG
        self.baseURL = "http://localhost:8080"
        #else
        self.baseURL = "https://api.moodapp.com"
        #endif

        // 配置URLSession
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)

        // 配置JSON解码器
        self.decoder = JSONDecoder()
        // 后端使用camelCase，无需转换
    }

    // MARK: - Generic Request
    func request<T: Codable>(
        endpoint: APIEndpoint,
        body: Encodable? = nil,
        contentType: String = "application/json"
    ) async throws -> T {
        // 构建URL
        guard let url = URL(string: baseURL + endpoint.path) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue(contentType, forHTTPHeaderField: "Content-Type")

        // 添加认证头
        if endpoint.requiresAuth {
            let token = try await TokenManager.shared.getValidAccessToken()
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        // 添加请求体
        if let body = body {
            if contentType == "application/x-www-form-urlencoded" {
                if let formData = body as? [String: String] {
                    let formString = formData.map { "\($0.key)=\($0.value)" }.joined(separator: "&")
                    request.httpBody = formString.data(using: .utf8)
                }
            } else {
                request.httpBody = try JSONEncoder().encode(body)
            }
        }

        // 发起请求
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        // 检查HTTP状态码
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        // 处理401未授权
        if httpResponse.statusCode == 401 {
            await TokenManager.shared.clearTokens()
            throw APIError.unauthorized
        }

        // 处理其他错误状态码
        guard (200...299).contains(httpResponse.statusCode) else {
            // 尝试解析错误信息
            if let errorResponse = try? decoder.decode(APIResponse<String>.self, from: data) {
                throw APIError.serverError(errorResponse.code, errorResponse.message)
            }
            throw APIError.serverError(httpResponse.statusCode, "服务器错误")
        }

        // 解析响应
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Login
    func login(username: String, password: String) async throws -> AuthResponse {
        let request = LoginRequest(username: username, password: password)
        let response: APIResponse<AuthResponse> = try await self.request(endpoint: .login, body: request)
        guard let authData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return authData
    }

    // MARK: - Register
    func register(username: String, password: String, nickname: String?) async throws -> AuthResponse {
        let request = RegisterRequest(username: username, password: password, nickname: nickname)
        let response: APIResponse<AuthResponse> = try await self.request(endpoint: .register, body: request)
        guard let authData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return authData
    }

    // MARK: - Refresh Token
    func refreshAccessToken(refreshToken: String) async throws -> AuthResponse {
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        let response: APIResponse<AuthResponse> = try await self.request(endpoint: .refreshToken, body: request)
        guard let authData = response.data else {
            throw APIError.tokenExpired
        }
        return authData
    }

    // MARK: - Ranking
    func getRanking(type: String, page: Int = 1, pageSize: Int = 50) async throws -> RankingResponse {
        let response: APIResponse<RankingResponse> = try await self.request(
            endpoint: .ranking(type: type, page: page, pageSize: pageSize)
        )
        guard let rankingData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return rankingData
    }

    func getMyRank(type: String) async throws -> RankingResponse {
        let response: APIResponse<RankingResponse> = try await self.request(
            endpoint: .myRank(type: type)
        )
        guard let rankingData = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return rankingData
    }

    func clearRankingCache() async throws {
        let _: APIResponse<String?> = try await self.request(endpoint: .clearRankingCache)
    }
}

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
    case profile
    case updateProfile

    // Mood
    case createMood
    case deleteMood(Int)
    case calendar(year: Int, month: Int)
    case dayDetail(date: String)

    // Stats
    case statsSummary
    case weekStats
    case monthStats

    // Report
    case weeklyReportList
    case weeklyReportDetail(Int)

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
        case .profile, .updateProfile:
            return "/api/user/profile"
        case .createMood:
            return "/api/mood/record"
        case .deleteMood(let id):
            return "/api/mood/record/\(id)"
        case .calendar(let year, let month):
            return "/api/mood/calendar?year=\(year)&month=\(month)"
        case .dayDetail(let date):
            return "/api/mood/day/\(date)"
        case .statsSummary:
            return "/api/stats/summary"
        case .weekStats:
            return "/api/stats/week"
        case .monthStats:
            return "/api/stats/month"
        case .weeklyReportList:
            return "/api/report/weekly/list"
        case .weeklyReportDetail(let id):
            return "/api/report/weekly/\(id)"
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
        case .login, .register, .refreshToken, .createMood:
            return .post
        case .updateProfile:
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
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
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
}

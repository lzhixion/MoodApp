//
//  AuthService.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

class AuthService {
    static let shared = AuthService()

    private init() {}

    // MARK: - Login
    func login(username: String, password: String) async throws -> User {
        // 1. 登录获取Token和用户信息
        let authResponse = try await NetworkManager.shared.login(username: username, password: password)

        // 2. 保存Token
        let tokenResponse = TokenResponse(
            accessToken: authResponse.accessToken,
            refreshToken: authResponse.refreshToken,
            expiresIn: authResponse.expiresIn
        )
        await TokenManager.shared.saveTokens(tokenResponse)

        // 3. 返回用户信息
        return User(
            id: authResponse.userId,
            username: authResponse.username,
            nickname: authResponse.nickname,
            avatar: nil,
            phone: nil,
            createdAt: nil
        )
    }

    // MARK: - Register
    func register(username: String, password: String, nickname: String?) async throws -> User {
        // 1. 注册获取Token和用户信息
        let authResponse = try await NetworkManager.shared.register(username: username, password: password, nickname: nickname)

        // 2. 保存Token
        let tokenResponse = TokenResponse(
            accessToken: authResponse.accessToken,
            refreshToken: authResponse.refreshToken,
            expiresIn: authResponse.expiresIn
        )
        await TokenManager.shared.saveTokens(tokenResponse)

        // 3. 返回用户信息
        return User(
            id: authResponse.userId,
            username: authResponse.username,
            nickname: authResponse.nickname,
            avatar: nil,
            phone: nil,
            createdAt: nil
        )
    }

    // MARK: - Logout
    func logout() async {
        await TokenManager.shared.clearTokens()
    }

    // MARK: - Get Current User
    func getCurrentUser() async throws -> User {
        let response: APIResponse<User> = try await NetworkManager.shared.request(endpoint: .profile)
        guard let user = response.data else {
            throw APIError.serverError(response.code, response.message)
        }
        return user
    }
}

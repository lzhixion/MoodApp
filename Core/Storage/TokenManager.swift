//
//  TokenManager.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation

/// Token管理器 - 使用类而非actor以避免并发隔离问题
final class TokenManager: @unchecked Sendable {
    static let shared = TokenManager()

    private let keychain = KeychainManager.shared
    private let lock = NSLock()

    private enum Keys {
        static let accessToken = "mood_access_token"
        static let refreshToken = "mood_refresh_token"
        static let expiresAt = "mood_token_expires_at"
    }

    // Token刷新状态
    private var isRefreshing = false
    private var refreshCompletions: [(Result<String, Error>) -> Void] = []

    private init() {}

    // MARK: - Public Methods

    /// 检查是否有有效Token
    func hasValidToken() -> Bool {
        return keychain.get(Keys.accessToken) != nil
    }

    /// 获取有效的AccessToken（自动刷新）
    func getValidAccessToken() async throws -> String {
        // 检查是否过期（提前5分钟刷新）
        if let expiresAtString = keychain.get(Keys.expiresAt),
           let expiresAt = ISO8601DateFormatter().date(from: expiresAtString),
           Date().addingTimeInterval(300) < expiresAt,
           let token = keychain.get(Keys.accessToken) {
            print("✅ [TokenManager] Using existing valid access token")
            return token
        }

        print("⚠️ [TokenManager] Token expired or not found, refreshing...")
        // 需要刷新Token
        return try await refreshTokenIfNeeded()
    }

    /// 保存Token
    func saveTokens(_ response: TokenResponse) {
        lock.lock()
        defer { lock.unlock() }

        keychain.set(response.accessToken, forKey: Keys.accessToken)
        keychain.set(response.refreshToken, forKey: Keys.refreshToken)

        let expiresAt = Date().addingTimeInterval(TimeInterval(response.expiresIn))
        let expiresAtString = ISO8601DateFormatter().string(from: expiresAt)
        keychain.set(expiresAtString, forKey: Keys.expiresAt)
    }

    /// 清除Token
    func clearTokens() {
        lock.lock()
        defer { lock.unlock() }

        keychain.delete(Keys.accessToken)
        keychain.delete(Keys.refreshToken)
        keychain.delete(Keys.expiresAt)
    }

    // MARK: - Private Methods

    private func refreshTokenIfNeeded() async throws -> String {
        // 使用 withCheckedThrowingContinuation 来桥接回调和 async/await
        return try await withCheckedThrowingContinuation { continuation in
            lock.lock()

            // 如果正在刷新，将continuation加入等待队列
            if isRefreshing {
                refreshCompletions.append { result in
                    continuation.resume(with: result)
                }
                lock.unlock()
                return
            }

            // 开始刷新
            isRefreshing = true
            lock.unlock()

            // 获取refreshToken
            guard let refreshToken = keychain.get(Keys.refreshToken) else {
                print("❌ [TokenManager] No refresh token available")
                let error = APIError.unauthorized
                finishRefresh(with: .failure(error))
                // 发送Token失效通知
                NotificationCenter.default.post(name: .tokenExpired, object: nil)
                continuation.resume(throwing: error)
                return
            }

            print("🔄 [TokenManager] Refreshing access token...")
            // 执行刷新
            Task {
                do {
                    let authResponse = try await NetworkManager.shared.refreshAccessToken(refreshToken: refreshToken)
                    // 将AuthResponse转换为TokenResponse用于保存
                    let tokenResponse = TokenResponse(
                        accessToken: authResponse.accessToken,
                        refreshToken: authResponse.refreshToken,
                        expiresIn: authResponse.expiresIn
                    )
                    self.saveTokens(tokenResponse)
                    let token = authResponse.accessToken
                    print("✅ [TokenManager] Token refreshed successfully")
                    self.finishRefresh(with: .success(token))
                    continuation.resume(returning: token)
                } catch {
                    print("❌ [TokenManager] Token refresh failed: \(error)")
                    self.clearTokens()
                    self.finishRefresh(with: .failure(error))
                    // 发送Token失效通知
                    NotificationCenter.default.post(name: .tokenExpired, object: nil)
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func finishRefresh(with result: Result<String, Error>) {
        lock.lock()
        let completions = refreshCompletions
        refreshCompletions.removeAll()
        isRefreshing = false
        lock.unlock()

        // 通知所有等待的请求
        for completion in completions {
            completion(result)
        }
    }
}

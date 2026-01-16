//
//  LoginViewModel.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import Foundation
import Combine

@MainActor
class LoginViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var nickname: String = ""
    @Published var isRegisterMode: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false

    // MARK: - Computed Properties
    var canLogin: Bool {
        !username.isEmpty && username.count >= 3 &&
        !password.isEmpty && password.count >= 6 &&
        !isLoading
    }

    var canRegister: Bool {
        !username.isEmpty && username.count >= 3 && username.count <= 20 &&
        !password.isEmpty && password.count >= 6 && password.count <= 20 &&
        password == confirmPassword &&
        !isLoading
    }

    var isFormValid: Bool {
        isRegisterMode ? canRegister : canLogin
    }

    // MARK: - Private Properties
    private let authService = AuthService.shared

    // MARK: - Methods

    func login(completion: @escaping (User?) -> Void) async {
        guard canLogin else { return }

        isLoading = true
        errorMessage = nil

        do {
            let user = try await authService.login(username: username, password: password)
            completion(user)
        } catch let error as APIError {
            showErrorMessage(error.localizedDescription ?? "登录失败")
            completion(nil)
        } catch {
            showErrorMessage("登录失败，请重试")
            completion(nil)
        }

        isLoading = false
    }

    func register(completion: @escaping (User?) -> Void) async {
        guard canRegister else { return }

        isLoading = true
        errorMessage = nil

        do {
            let nicknameToUse = nickname.isEmpty ? nil : nickname
            let user = try await authService.register(username: username, password: password, nickname: nicknameToUse)
            completion(user)
        } catch let error as APIError {
            showErrorMessage(error.localizedDescription ?? "注册失败")
            completion(nil)
        } catch {
            showErrorMessage("注册失败，请重试")
            completion(nil)
        }

        isLoading = false
    }

    func toggleMode() {
        isRegisterMode.toggle()
        // 清空表单
        password = ""
        confirmPassword = ""
        nickname = ""
        errorMessage = nil
    }

    // MARK: - Private Methods

    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}

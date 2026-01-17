//
//  ImageUploadService.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation
import UIKit

class ImageUploadService {
    static let shared = ImageUploadService()

    private init() {}

    // MARK: - Upload Single Image
    func uploadImage(_ image: UIImage, compressionQuality: CGFloat = 0.7) async throws -> String {
        // 压缩图片
        guard let imageData = image.jpegData(compressionQuality: compressionQuality) else {
            throw APIError.invalidResponse
        }

        // 创建multipart请求
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = try await createUploadRequest(boundary: boundary)
        request.httpBody = createMultipartBody(imageData: imageData, boundary: boundary)

        // 发送请求
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode, "上传失败")
        }

        // 解析响应
        let decoder = JSONDecoder()
        let apiResponse = try decoder.decode(APIResponse<[String: String]>.self, from: data)

        guard let urlMap = apiResponse.data, let imageUrl = urlMap["url"] else {
            throw APIError.serverError(apiResponse.code, apiResponse.message)
        }

        return imageUrl
    }

    // MARK: - Upload Multiple Images
    func uploadImages(_ images: [UIImage], compressionQuality: CGFloat = 0.7) async throws -> [String] {
        var uploadedUrls: [String] = []

        for image in images {
            let url = try await uploadImage(image, compressionQuality: compressionQuality)
            uploadedUrls.append(url)
        }

        return uploadedUrls
    }

    // MARK: - Helper Methods
    private func createUploadRequest(boundary: String) async throws -> URLRequest {
        let baseURL: String
        #if DEBUG
        baseURL = "http://localhost:8080"
        #else
        baseURL = "https://api.moodapp.com"
        #endif

        guard let url = URL(string: "\(baseURL)/api/file/upload") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        // 添加认证头
        let token = try await TokenManager.shared.getValidAccessToken()
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        return request
    }

    private func createMultipartBody(imageData: Data, boundary: String) -> Data {
        var body = Data()

        // 添加图片数据
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        // 结束boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        return body
    }
}

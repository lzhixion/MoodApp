//
//  ImageCacheManager.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import Foundation
import UIKit
import CryptoKit
import CommonCrypto

actor ImageCacheManager {
    static let shared = ImageCacheManager()

    // 内存缓存
    private let memoryCache = NSCache<NSString, UIImage>()

    // 磁盘缓存目录
    private let diskCacheURL: URL

    // 缓存配置
    private let maxMemoryCacheSize = 50 * 1024 * 1024  // 50MB
    private let maxDiskCacheAge: TimeInterval = 7 * 24 * 60 * 60  // 7天

    private init() {
        // 配置内存缓存
        memoryCache.totalCostLimit = maxMemoryCacheSize
        memoryCache.countLimit = 100

        // 配置磁盘缓存目录
        let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        diskCacheURL = cacheDirectory.appendingPathComponent("ImageCache")

        // 创建磁盘缓存目录
        try? FileManager.default.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)

        // 启动时清理过期缓存
        Task {
            await cleanExpiredCache()
        }
    }

    // MARK: - Get Image
    func getImage(for url: String) async -> UIImage? {
        let key = NSString(string: url)

        // 先从内存缓存获取
        if let cachedImage = memoryCache.object(forKey: key) {
            return cachedImage
        }

        // 从磁盘缓存获取
        if let diskImage = await loadImageFromDisk(url: url) {
            // 加载到内存缓存
            let cost = Int(diskImage.jpegData(compressionQuality: 1.0)?.count ?? 0)
            memoryCache.setObject(diskImage, forKey: key, cost: cost)
            return diskImage
        }

        // 从网络下载
        return await downloadImage(url: url)
    }

    // MARK: - Download Image
    private func downloadImage(url: String) async -> UIImage? {
        guard let imageURL = URL(string: url) else {
            return nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: imageURL)

            guard let image = UIImage(data: data) else {
                return nil
            }

            // 保存到缓存
            await saveToCache(image: image, url: url)

            return image
        } catch {
            print("Failed to download image: \(error)")
            return nil
        }
    }

    // MARK: - Save to Cache
    private func saveToCache(image: UIImage, url: String) {
        let key = NSString(string: url)

        // 保存到内存
        let cost = Int(image.jpegData(compressionQuality: 1.0)?.count ?? 0)
        memoryCache.setObject(image, forKey: key, cost: cost)

        // 保存到磁盘
        Task {
            await saveToDisk(image: image, url: url)
        }
    }

    // MARK: - Disk Cache
    private func loadImageFromDisk(url: String) async -> UIImage? {
        let filename = url.md5Hash
        let fileURL = diskCacheURL.appendingPathComponent(filename)

        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }

        // 检查文件是否过期
        if let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
           let modificationDate = attributes[.modificationDate] as? Date {
            if Date().timeIntervalSince(modificationDate) > maxDiskCacheAge {
                try? FileManager.default.removeItem(at: fileURL)
                return nil
            }
        }

        return UIImage(data: data)
    }

    private func saveToDisk(image: UIImage, url: String) {
        guard let data = image.jpegData(compressionQuality: 0.9) else {
            return
        }

        let filename = url.md5Hash
        let fileURL = diskCacheURL.appendingPathComponent(filename)

        try? data.write(to: fileURL)
    }

    // MARK: - Clear Cache
    func clearMemoryCache() {
        memoryCache.removeAllObjects()
    }

    func clearDiskCache() async {
        try? FileManager.default.removeItem(at: diskCacheURL)
        try? FileManager.default.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)
    }

    func clearAllCache() async {
        clearMemoryCache()
        await clearDiskCache()
    }

    // MARK: - Clean Expired
    private func cleanExpiredCache() async {
        guard let fileURLs = try? FileManager.default.contentsOfDirectory(
            at: diskCacheURL,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: .skipsHiddenFiles
        ) else {
            return
        }

        for fileURL in fileURLs {
            if let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
               let modificationDate = attributes[.modificationDate] as? Date {
                if Date().timeIntervalSince(modificationDate) > maxDiskCacheAge {
                    try? FileManager.default.removeItem(at: fileURL)
                }
            }
        }
    }

    // MARK: - Cache Size
    func getCacheSize() async -> Int64 {
        var totalSize: Int64 = 0

        guard let fileURLs = try? FileManager.default.contentsOfDirectory(
            at: diskCacheURL,
            includingPropertiesForKeys: [.fileSizeKey],
            options: .skipsHiddenFiles
        ) else {
            return 0
        }

        for fileURL in fileURLs {
            if let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
               let fileSize = attributes[.size] as? Int64 {
                totalSize += fileSize
            }
        }

        return totalSize
    }
}

// MARK: - String MD5 Extension
extension String {
    nonisolated var md5Hash: String {
        let data = Data(self.utf8)

        if #available(iOS 13.0, *) {
            let hash = Insecure.MD5.hash(data: data)
            return hash.map { String(format: "%02hhx", $0) }.joined()
        } else {
            var digest = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
            data.withUnsafeBytes {
                _ = CC_MD5($0.baseAddress, CC_LONG(data.count), &digest)
            }
            return digest.map { String(format: "%02hhx", $0) }.joined()
        }
    }
}


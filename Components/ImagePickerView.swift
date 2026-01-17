//
//  ImagePickerView.swift
//  MoodApp
//
//  Created on 2026/1/17.
//

import SwiftUI
import PhotosUI

// MARK: - Image Picker View
struct ImagePickerView: View {
    @Binding var selectedImages: [UIImage]
    let maxImages: Int

    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var isLoading = false

    var canAddMore: Bool {
        selectedImages.count < maxImages
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 已选图片展示
            if !selectedImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, image in
                            SelectedImageView(image: image) {
                                selectedImages.remove(at: index)
                            }
                        }

                        // 添加更多按钮
                        if canAddMore {
                            PhotosPicker(
                                selection: $selectedItems,
                                maxSelectionCount: maxImages - selectedImages.count,
                                matching: .images
                            ) {
                                AddImageButton()
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .frame(height: 100)
            } else {
                // 初始选择按钮
                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: maxImages,
                    matching: .images
                ) {
                    EmptyImagePickerView()
                }
            }

            // 提示文字
            if canAddMore {
                Text("最多可选择\(maxImages)张图片，已选择\(selectedImages.count)张")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .onChange(of: selectedItems) { newItems in
            Task {
                await loadImages(from: newItems)
            }
        }
    }

    // MARK: - Load Images
    private func loadImages(from items: [PhotosPickerItem]) async {
        isLoading = true

        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                await MainActor.run {
                    if selectedImages.count < maxImages {
                        selectedImages.append(image)
                    }
                }
            }
        }

        await MainActor.run {
            selectedItems = []
            isLoading = false
        }
    }
}

// MARK: - Selected Image View
struct SelectedImageView: View {
    let image: UIImage
    let onRemove: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            // 删除按钮
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .background(Circle().fill(Color.black.opacity(0.5)))
            }
            .offset(x: 4, y: -4)
        }
    }
}

// MARK: - Add Image Button
struct AddImageButton: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
            .foregroundColor(.gray)
            .frame(width: 80, height: 80)
            .overlay(
                Image(systemName: "plus")
                    .font(.system(size: 30))
                    .foregroundColor(.gray)
            )
    }
}

// MARK: - Empty Image Picker View
struct EmptyImagePickerView: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.title2)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("添加图片")
                    .font(.body)
                    .fontWeight(.medium)

                Text("点击选择图片（最多9张）")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Cached Async Image
struct CachedAsyncImage: View {
    let url: String
    @State private var image: UIImage?
    @State private var isLoading = true

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Image(systemName: "photo")
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            await loadImage()
        }
    }

    private func loadImage() async {
        let loadedImage = await ImageCacheManager.shared.getImage(for: url)
        await MainActor.run {
            self.image = loadedImage
            self.isLoading = false
        }
    }
}

//
//  TagChip.swift
//  MoodApp
//
//  Created on 2026/1/15.
//  Updated on 2026/1/18 - 支持TagConfig
//

import SwiftUI
import Combine

struct TagChip: View {
    let tag: TagConfig
    let isSelected: Bool
    let categoryColor: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = tag.icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                Text(tag.name)
                    .font(.system(size: 13))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected ?
                    (categoryColor ?? AppColors.primary) :
                    Color.gray.opacity(0.1)
            )
            .foregroundColor(isSelected ? .white : AppColors.textPrimary)
            .cornerRadius(16)
        }
    }
}

#Preview {
    HStack {
        TagChip(
            tag: TagConfig(id: 1, name: "工作", icon: "briefcase.fill", categoryId: 1, isSystem: true, sortOrder: 1),
            isSelected: true,
            categoryColor: Color(hex: "#FF9F43")
        ) {}
        TagChip(
            tag: TagConfig(id: 2, name: "休息", icon: "bed.double.fill", categoryId: 2, isSystem: true, sortOrder: 2),
            isSelected: false,
            categoryColor: nil
        ) {}
    }
    .padding()
}

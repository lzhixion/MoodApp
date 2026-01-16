//
//  TagChip.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI
import Combine

struct TagChip: View {
    let tag: Tag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = tag.icon {
                    Text(icon)
                        .font(.system(size: 14))
                }

                Text(tag.name)
                    .font(AppFonts.caption())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? AppColors.primary.opacity(0.15) : Color.white)
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? AppColors.primary : AppColors.divider, lineWidth: 1)
            )
            .foregroundColor(isSelected ? AppColors.primary : AppColors.textSecondary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HStack {
        TagChip(tag: Tag(id: 1, name: "工作", icon: "💼", category: nil, sortOrder: 1, isActive: true), isSelected: true) {}
        TagChip(tag: Tag(id: 2, name: "休息", icon: "🛋️", category: nil, sortOrder: 2, isActive: true), isSelected: false) {}
    }
    .padding()
}

//
//  MoodButton.swift
//  MoodApp
//
//  Created on 2026/1/15.
//

import SwiftUI

struct MoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.system(size: 40))

                Text(mood.name)
                    .font(AppFonts.caption())
                    .foregroundColor(isSelected ? AppColors.textPrimary : AppColors.textSecondary)
            }
            .frame(width: 95, height: 90)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? AppColors.moodColor(for: mood.rawValue).opacity(0.2) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? AppColors.moodColor(for: mood.rawValue) : AppColors.divider, lineWidth: isSelected ? 2 : 1)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
    }
}

#Preview {
    HStack {
        MoodButton(mood: .happy, isSelected: true) {}
        MoodButton(mood: .calm, isSelected: false) {}
    }
    .padding()
}

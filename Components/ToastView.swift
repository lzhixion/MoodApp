//
//  ToastView.swift
//  MoodApp
//
//  Toast提示组件
//

import SwiftUI
import Combine

// MARK: - Toast Manager
class ToastManager: ObservableObject {
    static let shared = ToastManager()

    @Published var toast: ToastModel?

    func show(_ message: String, type: ToastType = .info, duration: TimeInterval = 2.0) {
        toast = ToastModel(message: message, type: type, duration: duration)
    }

    func success(_ message: String) {
        show(message, type: .success)
    }

    func error(_ message: String) {
        show(message, type: .error)
    }

    func warning(_ message: String) {
        show(message, type: .warning)
    }

    func info(_ message: String) {
        show(message, type: .info)
    }
}

// MARK: - Toast Model
struct ToastModel: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let type: ToastType
    let duration: TimeInterval

    static func == (lhs: ToastModel, rhs: ToastModel) -> Bool {
        lhs.id == rhs.id
    }
}

enum ToastType {
    case success
    case error
    case warning
    case info

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .success: return AppColors.success
        case .error: return AppColors.error
        case .warning: return AppColors.warning
        case .info: return AppColors.info
        }
    }
}

// MARK: - Toast View
struct ToastView: View {
    let toast: ToastModel
    @Binding var isShowing: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: toast.type.icon)
                .font(.system(size: 20))
                .foregroundColor(.white)

            Text(toast.message)
                .font(AppFonts.body())
                .foregroundColor(.white)
                .lineLimit(2)

            Spacer()
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(toast.type.color.opacity(0.92))
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
                .shadow(color: toast.type.color.opacity(0.3), radius: 12, x: 0, y: 6)
        )
        .padding(.horizontal, AppSpacing.xl)
        .transition(.move(edge: .top).combined(with: .opacity))
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration) {
                withAnimation {
                    isShowing = false
                }
            }
        }
    }
}

// MARK: - Toast Modifier
struct ToastModifier: ViewModifier {
    @ObservedObject var toastManager = ToastManager.shared
    @State private var isShowing = false

    func body(content: Content) -> some View {
        ZStack {
            content

            if let toast = toastManager.toast, isShowing {
                VStack {
                    ToastView(toast: toast, isShowing: $isShowing)
                        .padding(.top, 50)
                    Spacer()
                }
                .zIndex(999)
            }
        }
        .onChange(of: toastManager.toast) { newValue in
            if newValue != nil {
                withAnimation(.spring()) {
                    isShowing = true
                }
            }
        }
    }
}

extension View {
    func toast() -> some View {
        modifier(ToastModifier())
    }
}

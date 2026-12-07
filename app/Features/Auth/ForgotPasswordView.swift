//
//  ForgotPasswordView.swift
//  LeanLife
//

import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
                Text("Reset your password")
                    .font(LeanLifeTheme.Typography.screenTitle())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)

                Text("Enter the email associated with your LeanLife account and we will send password reset instructions.")
                    .font(LeanLifeTheme.Typography.subheadline())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)

                if let error = viewModel.errorMessage {
                    StatusBannerView(style: .error, message: error) {
                        viewModel.errorMessage = nil
                    }
                }

                if let success = viewModel.resetSuccessMessage {
                    StatusBannerView(style: .success, message: success)
                }

                LeanLifeTextField(
                    title: "Account Email",
                    placeholder: "you@example.com",
                    text: $viewModel.resetEmail,
                    systemImage: "envelope.fill",
                    keyboardType: .emailAddress,
                    textContentType: .emailAddress,
                    autocapitalization: .never
                )

                PrimaryForestButton(
                    title: "Send Reset Link",
                    systemImage: "paperplane.fill",
                    isLoading: viewModel.isLoading,
                    isDisabled: viewModel.resetEmail.isEmpty
                ) {
                    Task { await viewModel.sendPasswordReset() }
                }

                Spacer()
            }
            .padding(LeanLifeTheme.Spacing.lg)
            .leanLifeScreenBackground()
            .navigationTitle("Forgot Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

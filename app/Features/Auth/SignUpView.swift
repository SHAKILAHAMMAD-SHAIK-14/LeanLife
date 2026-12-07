//
//  SignUpView.swift
//  LeanLife
//

import AuthenticationServices
import SwiftUI

struct SignUpView: View {
    @Environment(AppState.self) private var appState
    @Bindable var viewModel: AuthViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, email, password, confirm
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
                    LeanLifeLogoMark(size: 52)
                    Text("Create your account")
                        .font(LeanLifeTheme.Typography.heroTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    Text("Start with a personalized daily nutrition and movement plan built for your body.")
                        .font(LeanLifeTheme.Typography.subheadline())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }

                if let error = viewModel.errorMessage {
                    StatusBannerView(style: .error, message: error) {
                        viewModel.errorMessage = nil
                    }
                }

                VStack(spacing: LeanLifeTheme.Spacing.md) {
                    LeanLifeTextField(
                        title: "Full Name",
                        placeholder: "Alex Morgan",
                        text: $viewModel.fullName,
                        systemImage: "person.fill",
                        textContentType: .name,
                        autocapitalization: .words
                    )
                    .focused($focusedField, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .email }

                    LeanLifeTextField(
                        title: "Email Address",
                        placeholder: "you@example.com",
                        text: $viewModel.email,
                        systemImage: "envelope.fill",
                        keyboardType: .emailAddress,
                        textContentType: .emailAddress,
                        autocapitalization: .never
                    )
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .password }

                    LeanLifeSecureField(
                        title: "Password",
                        placeholder: "At least 8 chars, letter & number",
                        text: $viewModel.password,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .password)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .confirm }

                    LeanLifeSecureField(
                        title: "Confirm Password",
                        placeholder: "Re-enter password",
                        text: $viewModel.confirmPassword,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .confirm)
                    .submitLabel(.go)
                    .onSubmit {
                        focusedField = nil
                        Task { await viewModel.signUp(using: appState) }
                    }
                }

                PrimaryForestButton(
                    title: "Continue to Personal Setup",
                    systemImage: "arrow.right",
                    isLoading: viewModel.isLoading,
                    isDisabled: viewModel.fullName.isEmpty || viewModel.email.isEmpty || viewModel.password.isEmpty
                ) {
                    focusedField = nil
                    Task { await viewModel.signUp(using: appState) }
                }

                SignInWithAppleButton(.signUp) { request in
                    viewModel.prepareAppleRequest(request)
                } onCompletion: { result in
                    Task { await viewModel.handleAppleCompletion(result, using: appState) }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .clipShape(RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous))

                SocialAuthButton(provider: .google, isLoading: viewModel.isLoading) {
                    Task { await viewModel.signInWithGoogle(using: appState) }
                }
            }
            .padding(LeanLifeTheme.Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .leanLifeScreenBackground()
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }
}

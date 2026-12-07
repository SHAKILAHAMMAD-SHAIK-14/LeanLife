//
//  LoginView.swift
//  LeanLife
//

import AuthenticationServices
import SwiftUI

struct LoginView: View {
    @Environment(AppState.self) private var appState
    @Bindable var viewModel: AuthViewModel
    @State private var showForgotPassword = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
                    LeanLifeLogoMark(size: 52)
                    Text("Welcome back")
                        .font(LeanLifeTheme.Typography.heroTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    Text("Sign in to continue tracking your nutrition, movement, and progress.")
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
                        placeholder: "Enter your password",
                        text: $viewModel.password,
                        textContentType: .password
                    )
                    .focused($focusedField, equals: .password)
                    .submitLabel(.go)
                    .onSubmit {
                        focusedField = nil
                        Task { await viewModel.signIn(using: appState) }
                    }

                    HStack {
                        Spacer()
                        Button("Forgot Password?") {
                            viewModel.resetEmail = viewModel.email
                            viewModel.resetSuccessMessage = nil
                            viewModel.errorMessage = nil
                            showForgotPassword = true
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                }

                PrimaryForestButton(
                    title: "Sign In",
                    systemImage: "arrow.right",
                    isLoading: viewModel.isLoading,
                    isDisabled: viewModel.email.isEmpty || viewModel.password.isEmpty
                ) {
                    focusedField = nil
                    Task { await viewModel.signIn(using: appState) }
                }

                dividerRow

                VStack(spacing: LeanLifeTheme.Spacing.sm) {
                    SignInWithAppleButton(.signIn) { request in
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
            }
            .padding(LeanLifeTheme.Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .leanLifeScreenBackground()
        .navigationTitle("Sign In")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showForgotPassword) {
            ForgotPasswordView(viewModel: viewModel)
        }
    }

    private var dividerRow: some View {
        HStack(spacing: LeanLifeTheme.Spacing.sm) {
            Rectangle()
                .fill(LeanLifeTheme.Colors.border)
                .frame(height: 1)
            Text("or")
                .font(LeanLifeTheme.Typography.caption())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            Rectangle()
                .fill(LeanLifeTheme.Colors.border)
                .frame(height: 1)
        }
    }
}

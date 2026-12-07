//
//  WelcomeView.swift
//  LeanLife
//

import SwiftUI

struct WelcomeView: View {
    @Environment(AppState.self) private var appState
    @State private var authViewModel = AuthViewModel()
    @State private var showLogin = false
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xl) {
                    headerSection
                    highlightsCard
                    actionsSection
                }
                .padding(.horizontal, LeanLifeTheme.Spacing.lg)
                .padding(.vertical, LeanLifeTheme.Spacing.xl)
            }
            .leanLifeScreenBackground()
            .navigationDestination(isPresented: $showLogin) {
                LoginView(viewModel: authViewModel)
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView(viewModel: authViewModel)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
            HStack {
                LeanLifeLogoMark(size: 62)
                Spacer()
                Text("WELLNESS & NUTRITION")
                    .font(.caption.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(LeanLifeTheme.Colors.surface, in: Capsule())
            }

            Text("Sustainable weight loss,\nbuilt around real life.")
                .font(LeanLifeTheme.Typography.heroTitle())
                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Text("Track calories, macros, workouts, hydration, and body trends in one calm, intelligent workspace.")
                .font(LeanLifeTheme.Typography.body())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, LeanLifeTheme.Spacing.md)
    }

    private var highlightsCard: some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                featureRow(
                    icon: "fork.knife",
                    title: "Smart Calorie & Macro Clarity",
                    subtitle: "Log meals in seconds with balanced daily targets."
                )
                Divider()
                featureRow(
                    icon: "figure.run",
                    title: "Adaptive Movement Plans",
                    subtitle: "Guided workouts matched to your goal and schedule."
                )
                Divider()
                featureRow(
                    icon: "sparkles",
                    title: "Safety-First AI Health Coach",
                    subtitle: "Evidence-based guidance tailored to your daily rhythm."
                )
            }
        }
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: LeanLifeTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(LeanLifeTheme.Colors.solidAccent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(LeanLifeTheme.Typography.cardTitle())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                Text(subtitle)
                    .font(LeanLifeTheme.Typography.subheadline())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            }
        }
    }

    private var actionsSection: some View {
        VStack(spacing: LeanLifeTheme.Spacing.sm) {
            PrimaryForestButton(title: "Create Your Plan", systemImage: "arrow.right") {
                authViewModel.errorMessage = nil
                showSignUp = true
            }

            SecondarySageButton(title: "Sign In", systemImage: "person.crop.circle") {
                authViewModel.errorMessage = nil
                showLogin = true
            }

            Text(FirebaseManager.shared.isCloudReady ? "Synced with Firebase Cloud" : "Private local mode active until Firebase plist is linked")
                .font(.caption)
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                .padding(.top, 4)
        }
    }
}

#Preview {
    WelcomeView()
        .environment(AppState())
}

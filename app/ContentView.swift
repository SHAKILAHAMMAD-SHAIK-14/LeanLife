//
//  ContentView.swift
//  LeanLife
//

import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var bindableState = appState

        ZStack(alignment: .top) {
            Group {
                switch appState.sessionPhase {
                case .loading:
                    launchSplashView
                case .unauthenticated:
                    WelcomeView()
                case .onboarding:
                    if let profile = appState.profile {
                        OnboardingView(initialProfile: profile)
                    }
                case .authenticated:
                    mainTabView(selection: $bindableState.selectedTab)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: appState.sessionPhase)

            if let toast = appState.toast {
                ToastBannerView(message: toast.message, systemImage: toast.systemImage)
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .alert("Something Went Wrong", isPresented: Binding(
            get: { appState.globalError != nil },
            set: { if !$0 { appState.globalError = nil } }
        )) {
            Button("OK", role: .cancel) { appState.globalError = nil }
        } message: {
            Text(appState.globalError ?? "")
        }
    }

    private var launchSplashView: some View {
        VStack(spacing: LeanLifeTheme.Spacing.md) {
            LeanLifeLogoMark(size: 74)
            Text("LeanLife")
                .font(LeanLifeTheme.Typography.heroTitle())
                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
            ProgressView()
                .tint(LeanLifeTheme.Colors.forestGreen)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .leanLifeScreenBackground()
    }

    private func mainTabView(selection: Binding<MainTab>) -> some View {
        TabView(selection: selection) {
            DashboardView()
                .tabItem {
                    Label(MainTab.dashboard.title, systemImage: MainTab.dashboard.icon)
                }
                .tag(MainTab.dashboard)

            NutritionView()
                .tabItem {
                    Label(MainTab.nutrition.title, systemImage: MainTab.nutrition.icon)
                }
                .tag(MainTab.nutrition)

            WorkoutsView()
                .tabItem {
                    Label(MainTab.workouts.title, systemImage: MainTab.workouts.icon)
                }
                .tag(MainTab.workouts)

            ProgressTrackingView()
                .tabItem {
                    Label(MainTab.progress.title, systemImage: MainTab.progress.icon)
                }
                .tag(MainTab.progress)

            AICoachView()
                .tabItem {
                    Label(MainTab.coach.title, systemImage: MainTab.coach.icon)
                }
                .tag(MainTab.coach)
        }
        .tint(LeanLifeTheme.Colors.forestGreen)
    }
}

#Preview {
    ContentView()
        .environment(AppState())
}

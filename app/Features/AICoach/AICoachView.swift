//
//  AICoachView.swift
//  LeanLife
//

import SwiftUI

struct AICoachView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = AICoachViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                safetyHeader

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: LeanLifeTheme.Spacing.md) {
                            let messages = appState.snapshot?.coachMessages ?? []
                            if messages.isEmpty {
                                welcomeCoachCard
                                suggestionGrid
                            } else {
                                ForEach(messages) { msg in
                                    messageBubble(msg)
                                        .id(msg.id)
                                }
                            }

                            if viewModel.isThinking {
                                typingIndicator
                            }

                            if let error = viewModel.errorMessage {
                                StatusBannerView(style: .error, message: error) {
                                    viewModel.errorMessage = nil
                                }
                            }
                        }
                        .padding(LeanLifeTheme.Spacing.md)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: appState.snapshot?.coachMessages.count) { _, _ in
                        if let lastID = appState.snapshot?.coachMessages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }

                inputBar
            }
            .leanLifeScreenBackground()
            .navigationTitle("AI Health Coach")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !(appState.snapshot?.coachMessages.isEmpty ?? true) {
                        Button("Clear") {
                            Task { await appState.clearCoachHistory() }
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
    }

    private var safetyHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: FirebaseManager.shared.isCloudReady && FirebaseManager.shared.hasFunctionsLinked ? "checkmark.shield.fill" : "info.circle.fill")
                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                .font(.caption)
            Text(CoachSafetyPolicy.disclaimer)
                .font(.caption2)
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                .lineLimit(2)
        }
        .padding(.horizontal, LeanLifeTheme.Spacing.md)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LeanLifeTheme.Colors.surface)
    }

    private var welcomeCoachCard: some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                HStack(spacing: LeanLifeTheme.Spacing.sm) {
                    Image(systemName: "sparkles")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(LeanLifeTheme.heroGradient, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text("LeanLife Wellness Coach")
                            .font(LeanLifeTheme.Typography.cardTitle())
                        Text(FirebaseManager.shared.isCloudReady && FirebaseManager.shared.hasFunctionsLinked
                             ? "Connected securely via Firebase Cloud Functions"
                             : "Offline Guidance Mode (deploy Cloud Functions for live AI)")
                            .font(.caption2)
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                }

                Text("Ask about meal ideas, protein targets, overcoming plateaus, or safe workouts tailored to your daily log.")
                    .font(LeanLifeTheme.Typography.subheadline())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            }
        }
    }

    private var suggestionGrid: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
            Text("Suggested Questions")
                .font(LeanLifeTheme.Typography.caption())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)

            ForEach(CoachSafetyPolicy.suggestions) { suggestion in
                Button {
                    Task { await viewModel.sendMessage(appState: appState, overridePrompt: suggestion.prompt) }
                } label: {
                    LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
                        HStack(spacing: LeanLifeTheme.Spacing.sm) {
                            Image(systemName: suggestion.icon)
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            Text(suggestion.title)
                                .font(LeanLifeTheme.Typography.subheadline())
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        }
                    }
                }
                .buttonStyle(ScalePressButtonStyle())
            }
        }
    }

    private func messageBubble(_ message: CoachMessage) -> some View {
        HStack {
            if message.role == .user { Spacer(minLength: 40) }

            VStack(alignment: .leading, spacing: 6) {
                Text(message.content)
                    .font(LeanLifeTheme.Typography.body())
                    .foregroundStyle(message.role == .user ? .white : LeanLifeTheme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                        .foregroundStyle(message.role == .user ? Color.white.opacity(0.75) : LeanLifeTheme.Colors.textSecondary)

                    if message.isOfflineFallback {
                        Text("• Offline Guidance")
                            .font(.caption2)
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(message.role == .user ? LeanLifeTheme.Colors.forestGreen : LeanLifeTheme.Colors.surface)
            )

            if message.role == .assistant { Spacer(minLength: 32) }
        }
    }

    private var typingIndicator: some View {
        HStack {
            HStack(spacing: 8) {
                ProgressView()
                    .tint(LeanLifeTheme.Colors.forestGreen)
                Text("Thinking about your plan...")
                    .font(.caption)
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(LeanLifeTheme.Colors.surface, in: Capsule())
            Spacer()
        }
    }

    private var inputBar: some View {
        HStack(spacing: LeanLifeTheme.Spacing.xs) {
            TextField("Ask about meals, workouts, or habits...", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(LeanLifeTheme.Colors.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .focused($isInputFocused)

            Button {
                isInputFocused = false
                Task { await viewModel.sendMessage(appState: appState) }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking
                            ? LeanLifeTheme.Colors.sageGreen
                            : LeanLifeTheme.Colors.forestGreen
                    )
            }
            .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking)
            .accessibilityLabel("Send message")
        }
        .padding(.horizontal, LeanLifeTheme.Spacing.md)
        .padding(.vertical, 10)
        .background(LeanLifeTheme.Colors.background)
        .overlay(alignment: .top) {
            Divider()
        }
    }
}

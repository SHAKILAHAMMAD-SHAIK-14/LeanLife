//
//  AICoachViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class AICoachViewModel {
    var inputText: String = ""
    var isThinking: Bool = false
    var errorMessage: String?

    private let coachService = AICoachService.shared

    func sendMessage(appState: AppState, overridePrompt: String? = nil) async {
        let prompt = (overridePrompt ?? inputText).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, let profile = appState.profile else { return }

        errorMessage = nil
        if overridePrompt == nil {
            inputText = ""
        }

        let userMessage = CoachMessage(role: .user, content: prompt)
        await appState.appendCoachMessages([userMessage])

        isThinking = true
        defer { isThinking = false }

        let todayNutrition = appState.nutritionSummary(on: Date())
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recentWorkouts = (appState.snapshot?.workoutLogs ?? []).filter { $0.performedAt >= weekAgo }.count

        let context = CoachContextPayload(
            profile: profile,
            todayConsumedCalories: todayNutrition.totalCalories,
            todayBurnedCalories: appState.caloriesBurned(on: Date()),
            todayWaterMl: appState.waterIntake(on: Date()),
            todayProteinGrams: todayNutrition.totalProtein,
            recentWorkoutsCount: recentWorkouts
        )

        do {
            let reply = try await coachService.sendPrompt(
                prompt,
                history: appState.snapshot?.coachMessages ?? [],
                context: context
            )
            await appState.appendCoachMessages([reply])
        } catch {
            errorMessage = "Could not reach LeanLife Coach right now: \(error.localizedDescription)"
        }
    }
}

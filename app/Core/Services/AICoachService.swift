//
//  AICoachService.swift
//  LeanLife
//

import Foundation

#if canImport(FirebaseFunctions)
import FirebaseFunctions
#endif

struct CoachContextPayload: Sendable {
    let profile: UserProfile
    let todayConsumedCalories: Int
    let todayBurnedCalories: Int
    let todayWaterMl: Int
    let todayProteinGrams: Double
    let recentWorkoutsCount: Int
}

/// Communicates with the secured Firebase Cloud Function for AI coaching.
/// Never stores or sends private AI provider API keys from the iOS client.
@MainActor
final class AICoachService {
    static let shared = AICoachService()

    private let firebase = FirebaseManager.shared

    private init() {}

    func sendPrompt(
        _ prompt: String,
        history: [CoachMessage],
        context: CoachContextPayload
    ) async throws -> CoachMessage {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw NSError(domain: "AICoach", code: 400, userInfo: [NSLocalizedDescriptionKey: "Please enter a question for your coach."])
        }

        if let refusal = CoachSafetyPolicy.safetyRefusalIfNeeded(for: trimmed) {
            return CoachMessage(role: .assistant, content: refusal, isOfflineFallback: false)
        }

        #if canImport(FirebaseFunctions)
        if firebase.isCloudReady {
            let functions = Functions.functions()
            var payload: [String: Any] = [
                "message": trimmed,
                "recentHistory": history.suffix(6).map { [
                    "role": $0.role.rawValue,
                    "content": $0.content
                ] }
            ]

            if context.profile.privacySettings.shareContextWithAICoach {
                payload["wellnessContext"] = [
                    "goal": context.profile.goal.title,
                    "dietaryPreference": context.profile.dietaryPreference.title,
                    "dailyCalorieTarget": context.profile.dailyCalorieTarget,
                    "todayConsumedCalories": context.todayConsumedCalories,
                    "todayBurnedCalories": context.todayBurnedCalories,
                    "todayProteinGrams": Int(context.todayProteinGrams.rounded()),
                    "todayWaterMl": context.todayWaterMl,
                    "waterGoalMl": context.profile.dailyWaterGoalMl,
                    "recentWorkouts7d": context.recentWorkoutsCount
                ]
            }

            let result = try await functions.httpsCallable("leanlifeCoach").call(payload)
            if let dict = result.data as? [String: Any],
               let reply = dict["reply"] as? String,
               !reply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return CoachMessage(role: .assistant, content: reply, isOfflineFallback: false)
            }
        }
        #endif

        // Honest, helpful offline fallback while Firebase Cloud Functions is not yet linked/deployed.
        try await Task.sleep(for: .milliseconds(450))
        let fallbackReply = buildSafeOfflineGuidance(for: trimmed, context: context)
        return CoachMessage(role: .assistant, content: fallbackReply, isOfflineFallback: true)
    }

    private func buildSafeOfflineGuidance(for prompt: String, context: CoachContextPayload) -> String {
        let lower = prompt.lowercased()
        let remainingCalories = context.profile.remainingFoodCalories(consumed: context.todayConsumedCalories)
        let targetProtein = Int(context.profile.macroTargets.proteinGrams)
        let remainingProtein = max(0, targetProtein - Int(context.todayProteinGrams.rounded()))

        if lower.contains("dinner") || lower.contains("meal") || lower.contains("eat") || lower.contains("food") || lower.contains("protein") {
            return """
            Based on your \(context.profile.dietaryPreference.title) preference, you have roughly \(remainingCalories) kcal and \(remainingProtein) g of protein remaining toward today's target.

            A balanced option: pair a lean protein (such as herb-baked salmon, tofu/edamame, or grilled chicken) with two handfuls of non-starchy greens and a moderate slow-digesting carb like quinoa or roasted sweet potato. Aiming for 25–35 g protein per meal supports fullness and muscle retention.
            """
        }

        if lower.contains("workout") || lower.contains("exercise") || lower.contains("walk") || lower.contains("gym") {
            return """
            For your "\(context.profile.goal.title)" goal at a \(context.profile.activityLevel.title.lowercased()) baseline, try a 20–30 minute session combining brisk incline walking or Zone 2 cycling with 2–3 compound movements (goblet squats, push-ups, and dumbbell rows).

            You've logged \(context.recentWorkoutsCount) workout(s) in the last 7 days—consistency matters more than intensity. Warm up for 5 minutes and finish with gentle mobility work.
            """
        }

        if lower.contains("craving") || lower.contains("snack") || lower.contains("hungry") {
            return """
            Evening cravings often show up when daytime protein or hydration runs low (you're at \(context.todayWaterMl) / \(context.profile.dailyWaterGoalMl) ml of water today).

            Try drinking a full glass of water or herbal tea first, then choose a structured protein-plus-fiber snack like cottage cheese with berries, Greek yogurt, or an apple with a small portion of almonds.
            """
        }

        return """
        Here is your current snapshot: \(context.todayConsumedCalories) kcal consumed vs. a \(context.profile.dailyCalorieTarget) kcal food budget, \(context.todayBurnedCalories) kcal burned in workouts (tracked separately), and \(context.todayWaterMl) ml water logged today.

        Focus on three sustainable pillars today: hit your protein target (~\(targetProtein) g), add a 20–30 minute walk or strength session, and keep a steady, moderate deficit rather than rushing progress.
        """
    }
}

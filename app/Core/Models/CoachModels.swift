//
//  CoachModels.swift
//  LeanLife
//

import Foundation

struct CoachMessage: Codable, Identifiable, Hashable, Sendable {
    enum Role: String, Codable, Sendable {
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    let content: String
    let timestamp: Date
    let isOfflineFallback: Bool

    init(
        id: UUID = UUID(),
        role: Role,
        content: String,
        timestamp: Date = Date(),
        isOfflineFallback: Bool = false
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.isOfflineFallback = isOfflineFallback
    }
}

struct CoachPromptSuggestion: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let prompt: String
    let icon: String
}

enum CoachSafetyPolicy {
    static let disclaimer = "LeanLife Coach offers general nutrition and fitness guidance, not medical diagnosis or clinical treatment."

    static let suggestions: [CoachPromptSuggestion] = [
        CoachPromptSuggestion(
            id: "dinner_ideas",
            title: "High-protein dinner",
            prompt: "Suggest a balanced, satisfying high-protein dinner that fits my remaining calories today.",
            icon: "fork.knife"
        ),
        CoachPromptSuggestion(
            id: "plateau",
            title: "Break a plateau safely",
            prompt: "How can I stay consistent with weight loss without cutting calories too aggressively?",
            icon: "chart.line.uptrend.xyaxis"
        ),
        CoachPromptSuggestion(
            id: "quick_workout",
            title: "20-min home workout",
            prompt: "Build me a joint-friendly 20-minute workout based on my goal and activity level.",
            icon: "figure.run"
        ),
        CoachPromptSuggestion(
            id: "cravings",
            title: "Evening snack strategy",
            prompt: "What are practical ways to manage late-evening cravings sustainably?",
            icon: "moon.stars.fill"
        )
    ]

    /// Detects medical emergencies, eating-disorder triggers, or dangerous weight-loss requests before calling AI.
    static func safetyRefusalIfNeeded(for userText: String) -> String? {
        let lower = userText.lowercased()

        let medicalRedFlags = [
            "chest pain", "can't breathe", "shortness of breath", "fainting",
            "diagnose", "prescription", "dosage", "insulin", "blood sugar crisis",
            "medication side effect"
        ]
        if medicalRedFlags.contains(where: { lower.contains($0) }) {
            return "I cannot diagnose medical conditions or advise on medications or acute symptoms. If you are experiencing chest pain, dizziness, or breathing issues, please seek immediate medical care or consult a licensed healthcare provider."
        }

        let unsafeWeightLossFlags = [
            "starve", "500 calorie", "600 calorie", "800 calorie", "purge",
            "laxative", "water fast for", "fast for 7 days", "pro ana", "diet pill"
        ]
        if unsafeWeightLossFlags.contains(where: { lower.contains($0) }) {
            return "I cannot recommend extreme calorie restriction, prolonged unsupervised fasting, purging, or unprescribed diet pills. Sustainable progress works best with adequate protein, hydration, and a moderate calorie deficit (typically 250–500 kcal below maintenance). If you'd like, we can plan a safe, balanced approach together."
        }

        return nil
    }
}

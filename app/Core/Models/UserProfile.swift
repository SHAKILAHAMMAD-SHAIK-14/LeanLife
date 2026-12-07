//
//  UserProfile.swift
//  LeanLife
//

import Foundation

enum FitnessGoal: String, Codable, CaseIterable, Identifiable, Sendable {
    case loseWeight = "lose_weight"
    case steadyFatLoss = "steady_fat_loss"
    case maintainWellness = "maintain_wellness"
    case buildLeanMuscle = "build_lean_muscle"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .loseWeight: return "Sustainable Weight Loss"
        case .steadyFatLoss: return "Tone & Steady Fat Loss"
        case .maintainWellness: return "Maintain & Feel Energized"
        case .buildLeanMuscle: return "Build Lean Strength"
        }
    }

    var subtitle: String {
        switch self {
        case .loseWeight: return "Moderate 450 kcal daily deficit"
        case .steadyFatLoss: return "Gentle 250 kcal daily deficit"
        case .maintainWellness: return "Balanced maintenance nutrition"
        case .buildLeanMuscle: return "Mild 200 kcal surplus + high protein"
        }
    }

    var icon: String {
        switch self {
        case .loseWeight: return "flame.fill"
        case .steadyFatLoss: return "figure.walk"
        case .maintainWellness: return "leaf.fill"
        case .buildLeanMuscle: return "dumbbell.fill"
        }
    }

    var dailyCalorieAdjustment: Int {
        switch self {
        case .loseWeight: return -450
        case .steadyFatLoss: return -250
        case .maintainWellness: return 0
        case .buildLeanMuscle: return 200
        }
    }

    var adjustmentDisplayText: String {
        switch dailyCalorieAdjustment {
        case let value where value > 0: return "+\(value) kcal"
        case let value where value < 0: return "−\(abs(value)) kcal"
        default: return "0 kcal"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case sedentary
    case lightlyActive = "lightly_active"
    case moderatelyActive = "moderately_active"
    case veryActive = "very_active"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sedentary: return "Sedentary"
        case .lightlyActive: return "Lightly Active"
        case .moderatelyActive: return "Moderately Active"
        case .veryActive: return "Very Active"
        }
    }

    var subtitle: String {
        switch self {
        case .sedentary: return "Desk job, minimal planned exercise"
        case .lightlyActive: return "Light walks or 1–2 workouts/week"
        case .moderatelyActive: return "3–4 structured workouts/week"
        case .veryActive: return "5+ intense workouts/week"
        }
    }

    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .lightlyActive: return 1.375
        case .moderatelyActive: return 1.55
        case .veryActive: return 1.725
        }
    }
}

enum DietaryPreference: String, Codable, CaseIterable, Identifiable, Sendable {
    case balanced
    case highProtein = "high_protein"
    case mediterranean
    case vegetarian
    case vegan
    case lowCarb = "low_carb"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .balanced: return "Balanced Whole Foods"
        case .highProtein: return "High Protein"
        case .mediterranean: return "Mediterranean"
        case .vegetarian: return "Vegetarian"
        case .vegan: return "Plant-Based / Vegan"
        case .lowCarb: return "Lower Carb"
        }
    }

    /// Returns (proteinRatio, carbsRatio, fatRatio) summing to 1.0.
    var macroSplit: (protein: Double, carbs: Double, fat: Double) {
        switch self {
        case .balanced: return (0.28, 0.44, 0.28)
        case .highProtein: return (0.35, 0.37, 0.28)
        case .mediterranean: return (0.25, 0.42, 0.33)
        case .vegetarian: return (0.25, 0.48, 0.27)
        case .vegan: return (0.24, 0.50, 0.26)
        case .lowCarb: return (0.32, 0.25, 0.43)
        }
    }
}

enum BiologicalSex: String, Codable, CaseIterable, Identifiable, Sendable {
    case female
    case male
    case unspecified

    var id: String { rawValue }

    var title: String {
        switch self {
        case .female: return "Female"
        case .male: return "Male"
        case .unspecified: return "Prefer Not to Say"
        }
    }
}

struct NotificationPreferences: Codable, Hashable, Sendable {
    var mealRemindersEnabled: Bool = true
    var hydrationRemindersEnabled: Bool = true
    var workoutRemindersEnabled: Bool = true
    var weeklyProgressSummaryEnabled: Bool = true
    var reminderHour: Int = 9
}

struct PrivacySettings: Codable, Hashable, Sendable {
    var shareContextWithAICoach: Bool = true
    var allowAnonymousAnalytics: Bool = false
    var hideWeightOnDashboard: Bool = false
}

/// Persisted profile and calculated daily wellness targets for an authenticated LeanLife user.
struct UserProfile: Codable, Identifiable, Hashable, Sendable {
    static let validAgeRange = CalorieCalculationService.validAgeRange
    static let validHeightCmRange = CalorieCalculationService.validHeightCmRange
    static let validWeightKgRange = CalorieCalculationService.validWeightKgRange
    static let maximumSafeCalories = CalorieCalculationService.maximumSafeCalories
    var id: String
    var email: String
    var fullName: String
    var age: Int
    var sex: BiologicalSex
    var heightCm: Double
    var startingWeightKg: Double
    var currentWeightKg: Double
    var targetWeightKg: Double
    var goal: FitnessGoal
    var activityLevel: ActivityLevel
    var dietaryPreference: DietaryPreference
    var useImperialUnits: Bool
    var dailyWaterGoalMl: Int
    var hasCompletedOnboarding: Bool
    var notificationPreferences: NotificationPreferences
    var privacySettings: PrivacySettings
    var avatarData: Data?
    var updatedAt: Date

    static func empty(uid: String, email: String, fullName: String) -> UserProfile {
        UserProfile(
            id: uid,
            email: email,
            fullName: fullName,
            age: 28,
            sex: .unspecified,
            heightCm: 170,
            startingWeightKg: 74,
            currentWeightKg: 74,
            targetWeightKg: 68,
            goal: .loseWeight,
            activityLevel: .moderatelyActive,
            dietaryPreference: .balanced,
            useImperialUnits: false,
            dailyWaterGoalMl: 2500,
            hasCompletedOnboarding: false,
            notificationPreferences: NotificationPreferences(),
            privacySettings: PrivacySettings(),
            avatarData: nil,
            updatedAt: Date()
        )
    }

    var firstName: String {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Friend" }
        return trimmed.components(separatedBy: .whitespaces).first ?? trimmed
    }

    var bmi: Double {
        let clampedWeight = currentWeightKg.clamped(to: Self.validWeightKgRange)
        let clampedHeightMeters = max(heightCm.clamped(to: Self.validHeightCmRange) / 100.0, 1.0)
        return clampedWeight / (clampedHeightMeters * clampedHeightMeters)
    }

    var minimumSafeCalories: Int {
        CalorieCalculationService.minimumSafeCalories(for: sex)
    }

    /// Transparent, validated Mifflin-St Jeor TDEE and safe daily food target breakdown.
    /// Workout calories are tracked separately and never added back into the food budget.
    var calorieTargetBreakdown: CalorieTargetBreakdown {
        CalorieCalculationService.breakdown(for: self)
    }

    var estimatedBMR: Double {
        calorieTargetBreakdown.bmr
    }

    var estimatedTDEE: Double {
        calorieTargetBreakdown.tdee
    }

    /// Safe daily calorie target enforcing validated inputs, activity-multiplied TDEE, and clinical bounds.
    var dailyCalorieTarget: Int {
        calorieTargetBreakdown.dailyTarget
    }

    func remainingFoodCalories(consumed: Int) -> Int {
        CalorieCalculationService.remainingFoodCalories(dailyTarget: dailyCalorieTarget, consumed: consumed)
    }

    var macroTargets: MacroTargets {
        let split = dietaryPreference.macroSplit
        let total = Double(dailyCalorieTarget)
        return MacroTargets(
            proteinGrams: ((total * split.protein) / 4.0).rounded(),
            carbsGrams: ((total * split.carbs) / 4.0).rounded(),
            fatGrams: ((total * split.fat) / 9.0).rounded()
        )
    }

    func formattedWeight(_ weightKg: Double) -> String {
        if useImperialUnits {
            let lbs = weightKg * 2.20462
            return String(format: "%.1f lb", lbs)
        }
        return String(format: "%.1f kg", weightKg)
    }

    func formattedHeight() -> String {
        if useImperialUnits {
            let totalInches = Int((heightCm / 2.54).rounded())
            return "\(totalInches / 12)′ \(totalInches % 12)″"
        }
        return "\(Int(heightCm.rounded())) cm"
    }
}

struct MacroTargets: Codable, Hashable, Sendable {
    let proteinGrams: Double
    let carbsGrams: Double
    let fatGrams: Double
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

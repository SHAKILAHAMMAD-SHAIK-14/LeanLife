//
//  CalorieCalculationService.swift
//  LeanLife
//
//  Deterministic, validated calorie target calculation using Mifflin-St Jeor BMR,
//  activity-multiplied TDEE, goal-based adjustment, and clinical safety bounds.
//  Workout calories are tracked separately and never added back to the food budget.
//

import Foundation

struct CalorieTargetBreakdown: Equatable, Hashable, Sendable {
    let validatedAge: Int
    let validatedHeightCm: Double
    let validatedWeightKg: Double
    let bmr: Double
    let activityMultiplier: Double
    let tdee: Double
    let goalAdjustment: Int
    let unclampedTarget: Int
    let minimumSafeCalories: Int
    let maximumSafeCalories: Int
    let dailyTarget: Int

    var wasClampedToSafeMinimum: Bool {
        unclampedTarget < minimumSafeCalories
    }

    var wasClampedToSafeMaximum: Bool {
        unclampedTarget > maximumSafeCalories
    }
}

enum CalorieCalculationService {
    static let validAgeRange = 13...110
    static let validHeightCmRange = 100.0...250.0
    static let validWeightKgRange = 25.0...350.0
    static let maximumSafeCalories = 4200

    static func minimumSafeCalories(for sex: BiologicalSex) -> Int {
        sex == .male ? 1500 : 1200
    }

    static func areInputsValid(
        age: Int,
        heightCm: Double,
        currentWeightKg: Double,
        targetWeightKg: Double? = nil
    ) -> Bool {
        guard validAgeRange.contains(age),
              validHeightCmRange.contains(heightCm),
              validWeightKgRange.contains(currentWeightKg) else {
            return false
        }
        if let targetWeightKg, !validWeightKgRange.contains(targetWeightKg) {
            return false
        }
        return true
    }

    static func breakdown(for profile: UserProfile) -> CalorieTargetBreakdown {
        breakdown(
            age: profile.age,
            sex: profile.sex,
            heightCm: profile.heightCm,
            weightKg: profile.currentWeightKg,
            activityLevel: profile.activityLevel,
            goal: profile.goal
        )
    }

    static func breakdown(
        age: Int,
        sex: BiologicalSex,
        heightCm: Double,
        weightKg: Double,
        activityLevel: ActivityLevel,
        goal: FitnessGoal
    ) -> CalorieTargetBreakdown {
        let clampedAge = min(max(age, validAgeRange.lowerBound), validAgeRange.upperBound)
        let clampedHeight = min(max(heightCm, validHeightCmRange.lowerBound), validHeightCmRange.upperBound)
        let clampedWeight = min(max(weightKg, validWeightKgRange.lowerBound), validWeightKgRange.upperBound)

        let sexOffset: Double
        switch sex {
        case .male: sexOffset = 5
        case .female: sexOffset = -161
        case .unspecified: sexOffset = -78
        }

        let bmr = (10.0 * clampedWeight) + (6.25 * clampedHeight) - (5.0 * Double(clampedAge)) + sexOffset
        let tdee = bmr * activityLevel.multiplier
        let adjustment = goal.dailyCalorieAdjustment
        let unclamped = Int((tdee + Double(adjustment)).rounded())
        let minSafe = minimumSafeCalories(for: sex)
        let maxSafe = maximumSafeCalories
        let dailyTarget = max(minSafe, min(unclamped, maxSafe))

        return CalorieTargetBreakdown(
            validatedAge: clampedAge,
            validatedHeightCm: clampedHeight,
            validatedWeightKg: clampedWeight,
            bmr: bmr,
            activityMultiplier: activityLevel.multiplier,
            tdee: tdee,
            goalAdjustment: adjustment,
            unclampedTarget: unclamped,
            minimumSafeCalories: minSafe,
            maximumSafeCalories: maxSafe,
            dailyTarget: dailyTarget
        )
    }

    /// Remaining food budget for the day. Workout calories burned are tracked separately
    /// and intentionally not added back to the food budget.
    static func remainingFoodCalories(dailyTarget: Int, consumed: Int) -> Int {
        max(0, dailyTarget - max(0, consumed))
    }
}

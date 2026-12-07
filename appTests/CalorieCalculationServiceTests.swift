//
//  CalorieCalculationServiceTests.swift
//  appTests
//

import XCTest
@testable import app

@MainActor
final class CalorieCalculationServiceTests: XCTestCase {

    func testMifflinStJeorAndTDEECalculationForDefaultProfile() {
        let profile = UserProfile.empty(uid: "u1", email: "test@leanlife.app", fullName: "Test User")
        let breakdown = profile.calorieTargetBreakdown

        // BMR = 10*74 + 6.25*170 - 5*28 - 78 = 740 + 1062.5 - 140 - 78 = 1584.5
        XCTAssertEqual(breakdown.bmr, 1584.5, accuracy: 0.01)
        // TDEE = 1584.5 * 1.55 = 2455.975
        XCTAssertEqual(breakdown.tdee, 2455.975, accuracy: 0.01)
        XCTAssertEqual(breakdown.goalAdjustment, -450)
        // 2455.975 - 450 = 2005.975 -> 2006
        XCTAssertEqual(breakdown.dailyTarget, 2006)
        XCTAssertFalse(breakdown.wasClampedToSafeMinimum)
        XCTAssertFalse(breakdown.wasClampedToSafeMaximum)
    }

    func testSexOffsetsAndGoalAdjustments() {
        let maleMaintain = CalorieCalculationService.breakdown(
            age: 30,
            sex: .male,
            heightCm: 180,
            weightKg: 80,
            activityLevel: .lightlyActive,
            goal: .maintainWellness
        )
        // BMR = 800 + 1125 - 150 + 5 = 1780; TDEE = 1780 * 1.375 = 2447.5 -> 2448
        XCTAssertEqual(maleMaintain.bmr, 1780, accuracy: 0.01)
        XCTAssertEqual(maleMaintain.tdee, 2447.5, accuracy: 0.01)
        XCTAssertEqual(maleMaintain.dailyTarget, 2448)

        let femaleSurplus = CalorieCalculationService.breakdown(
            age: 30,
            sex: .female,
            heightCm: 165,
            weightKg: 60,
            activityLevel: .moderatelyActive,
            goal: .buildLeanMuscle
        )
        // BMR = 600 + 1031.25 - 150 - 161 = 1320.25; TDEE = 1320.25 * 1.55 = 2046.3875; +200 -> 2246
        XCTAssertEqual(femaleSurplus.bmr, 1320.25, accuracy: 0.01)
        XCTAssertEqual(femaleSurplus.goalAdjustment, 200)
        XCTAssertEqual(femaleSurplus.dailyTarget, 2246)
    }

    func testSafeMinimumAndMaximumGuardrails() {
        let femaleFloor = CalorieCalculationService.breakdown(
            age: 65,
            sex: .female,
            heightCm: 150,
            weightKg: 45,
            activityLevel: .sedentary,
            goal: .loseWeight
        )
        XCTAssertEqual(femaleFloor.minimumSafeCalories, 1200)
        XCTAssertTrue(femaleFloor.wasClampedToSafeMinimum)
        XCTAssertEqual(femaleFloor.dailyTarget, 1200)

        let maleFloor = CalorieCalculationService.breakdown(
            age: 65,
            sex: .male,
            heightCm: 160,
            weightKg: 50,
            activityLevel: .sedentary,
            goal: .loseWeight
        )
        XCTAssertEqual(maleFloor.minimumSafeCalories, 1500)
        XCTAssertTrue(maleFloor.wasClampedToSafeMinimum)
        XCTAssertEqual(maleFloor.dailyTarget, 1500)

        let ceiling = CalorieCalculationService.breakdown(
            age: 22,
            sex: .male,
            heightCm: 210,
            weightKg: 180,
            activityLevel: .veryActive,
            goal: .buildLeanMuscle
        )
        XCTAssertTrue(ceiling.wasClampedToSafeMaximum)
        XCTAssertEqual(ceiling.dailyTarget, CalorieCalculationService.maximumSafeCalories)
    }

    func testInputValidationAndOutOfRangeClamping() {
        XCTAssertFalse(CalorieCalculationService.areInputsValid(age: 10, heightCm: 170, currentWeightKg: 70))
        XCTAssertFalse(CalorieCalculationService.areInputsValid(age: 28, heightCm: 80, currentWeightKg: 70))
        XCTAssertFalse(CalorieCalculationService.areInputsValid(age: 28, heightCm: 170, currentWeightKg: 15))
        XCTAssertFalse(CalorieCalculationService.areInputsValid(age: 28, heightCm: 170, currentWeightKg: 70, targetWeightKg: 400))
        XCTAssertTrue(CalorieCalculationService.areInputsValid(age: 28, heightCm: 170, currentWeightKg: 70, targetWeightKg: 65))

        let clamped = CalorieCalculationService.breakdown(
            age: 2,
            sex: .unspecified,
            heightCm: 40,
            weightKg: 5,
            activityLevel: .sedentary,
            goal: .maintainWellness
        )
        XCTAssertEqual(clamped.validatedAge, CalorieCalculationService.validAgeRange.lowerBound)
        XCTAssertEqual(clamped.validatedHeightCm, CalorieCalculationService.validHeightCmRange.lowerBound)
        XCTAssertEqual(clamped.validatedWeightKg, CalorieCalculationService.validWeightKgRange.lowerBound)
        XCTAssertGreaterThanOrEqual(clamped.dailyTarget, 1200)
    }

    func testWorkoutCaloriesAreTrackedSeparatelyFromFoodBudget() async throws {
        var profile = UserProfile.empty(uid: "u2", email: "coach@leanlife.app", fullName: "Alex")
        profile.age = 28
        profile.sex = .unspecified
        profile.heightCm = 170
        profile.currentWeightKg = 74
        profile.activityLevel = .moderatelyActive
        profile.goal = .loseWeight
        // dailyCalorieTarget = 2006

        XCTAssertEqual(profile.remainingFoodCalories(consumed: 1500), 506)
        XCTAssertEqual(profile.remainingFoodCalories(consumed: 2300), 0)
        XCTAssertEqual(profile.remainingFoodCalories(consumed: -100), 2006)

        // Ensure offline AI Coach guidance does NOT add todayBurnedCalories back into remaining food budget
        let context = CoachContextPayload(
            profile: profile,
            todayConsumedCalories: 1500,
            todayBurnedCalories: 600,
            todayWaterMl: 1500,
            todayProteinGrams: 90,
            recentWorkoutsCount: 3
        )
        let reply = try await AICoachService.shared.sendPrompt(
            "What should I eat for dinner?",
            history: [],
            context: context
        )
        XCTAssertTrue(reply.content.contains("506 kcal"), "Expected remaining budget 506 kcal without adding workout burn, got: \(reply.content)")
        XCTAssertFalse(reply.content.contains("1106 kcal"))
    }
}

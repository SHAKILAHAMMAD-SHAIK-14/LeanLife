//
//  ProgressViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class ProgressViewModel {
    var selectedTimeframe: ProgressTimeframe = .month
    var showLogWeightSheet = false
    var weightInput: String = ""
    var weightNote: String = ""
    var errorMessage: String?

    func weightChartPoints(appState: AppState) -> [WeightChartPoint] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -selectedTimeframe.days, to: Date()) ?? Date()
        let entries = (appState.snapshot?.weightEntries ?? [])
            .filter { $0.recordedAt >= cutoff }
            .sorted { $0.recordedAt < $1.recordedAt }

        return entries.map { WeightChartPoint(id: $0.id, date: $0.recordedAt, weightKg: $0.weightKg) }
    }

    func weeklyCaloriePoints(appState: AppState) -> [DailyCalorieChartPoint] {
        let calendar = Calendar.current
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: Date()) else { return nil }
            let summary = appState.nutritionSummary(on: day)
            let burned = appState.caloriesBurned(on: day)
            let label = day.formatted(.dateTime.weekday(.narrow))
            let id = day.formatted(.iso8601.year().month().day())
            return DailyCalorieChartPoint(id: id, label: label, consumed: summary.totalCalories, burned: burned)
        }
    }

    func periodReport(appState: AppState) -> PeriodWellnessReport {
        let calendar = Calendar.current
        let days = selectedTimeframe.days
        let cutoff = calendar.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        let foods = (appState.snapshot?.foodEntries ?? []).filter { $0.loggedAt >= cutoff }
        let workouts = (appState.snapshot?.workoutLogs ?? []).filter { $0.performedAt >= cutoff }
        let waters = (appState.snapshot?.waterLogs ?? []).filter { $0.loggedAt >= cutoff }
        let weights = (appState.snapshot?.weightEntries ?? [])
            .filter { $0.recordedAt >= cutoff }
            .sorted { $0.recordedAt < $1.recordedAt }

        let activeFoodDays = max(1, Set(foods.map { calendar.startOfDay(for: $0.loggedAt) }).count)
        let activeWaterDays = max(1, Set(waters.map { calendar.startOfDay(for: $0.loggedAt) }).count)

        let avgIntake = foods.isEmpty ? 0 : foods.reduce(0) { $0 + $1.calories } / activeFoodDays
        let totalBurn = workouts.reduce(0) { $0 + $1.caloriesBurned }
        let avgBurn = totalBurn / max(1, days)
        let totalMinutes = workouts.reduce(0) { $0 + $1.durationMinutes }
        let avgWater = waters.isEmpty ? 0 : max(0, waters.reduce(0) { $0 + $1.amountMl }) / activeWaterDays

        let weightDelta: Double? = {
            guard let first = weights.first, let last = weights.last, weights.count >= 2 else { return nil }
            return last.weightKg - first.weightKg
        }()

        return PeriodWellnessReport(
            timeframe: selectedTimeframe,
            averageDailyIntake: avgIntake,
            averageDailyBurn: avgBurn,
            workoutCount: workouts.count,
            totalWorkoutMinutes: totalMinutes,
            averageWaterMl: avgWater,
            weightDeltaKg: weightDelta
        )
    }

    func goalCompletionProgress(profile: UserProfile) -> Double {
        let start = profile.startingWeightKg
        let current = profile.currentWeightKg
        let target = profile.targetWeightKg
        let totalSpan = abs(start - target)
        guard totalSpan > 0.1 else { return 1.0 }
        let remaining = abs(current - target)
        return min(max(1.0 - (remaining / totalSpan), 0.0), 1.0)
    }

    func saveWeight(appState: AppState) async -> Bool {
        errorMessage = nil
        guard let profile = appState.profile else { return false }
        guard let numeric = Double(weightInput.replacingOccurrences(of: ",", with: ".")) else {
            errorMessage = "Please enter a valid numeric weight."
            return false
        }
        let kg = profile.useImperialUnits ? numeric / 2.20462 : numeric
        do {
            try await appState.logWeight(weightKg: kg, note: weightNote)
            weightInput = ""
            weightNote = ""
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}

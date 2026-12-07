//
//  DashboardViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    var showProfileSheet = false
    var showQuickWeightSheet = false
    var showQuickMealSheet = false
    var showCalorieBreakdownSheet = false
    var quickWeightInput: String = ""
    var quickWeightNote: String = ""
    var weightError: String?

    func greetingPrefix(for date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    func motivationalInsight(appState: AppState) -> (title: String, message: String, icon: String) {
        guard let profile = appState.profile else {
            return ("Stay Consistent", "Small daily habits compound into lasting health.", "leaf.fill")
        }

        let todaySummary = appState.nutritionSummary(on: Date())
        let water = appState.waterIntake(on: Date())
        let workouts = appState.workouts(on: Date())

        if todaySummary.entries.isEmpty {
            return (
                "Fuel Your Morning",
                "Logging breakfast early helps stabilize energy and hit your \(Int(profile.macroTargets.proteinGrams)) g protein target.",
                "sunrise.fill"
            )
        }
        if water < profile.dailyWaterGoalMl / 2 {
            return (
                "Hydration Boost",
                "You're at \(water) ml today. A glass of water before your next meal supports appetite balance.",
                "drop.fill"
            )
        }
        if workouts.isEmpty {
            return (
                "Move Gently Today",
                "A 20-minute brisk walk or mobility flow adds momentum without stressing recovery.",
                "figure.walk"
            )
        }
        return (
            "Strong Daily Rhythm",
            "You have logged nutrition, movement, and hydration today. Keep protecting your sleep tonight.",
            "sparkles"
        )
    }

    func saveQuickWeight(appState: AppState) async -> Bool {
        weightError = nil
        guard let profile = appState.profile else { return false }
        guard let rawValue = Double(quickWeightInput.replacingOccurrences(of: ",", with: ".")) else {
            weightError = "Please enter a valid number."
            return false
        }
        let weightKg = profile.useImperialUnits ? rawValue / 2.20462 : rawValue
        do {
            try await appState.logWeight(weightKg: weightKg, note: quickWeightNote)
            quickWeightInput = ""
            quickWeightNote = ""
            return true
        } catch {
            weightError = error.localizedDescription
            return false
        }
    }
}

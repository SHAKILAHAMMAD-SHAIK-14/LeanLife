//
//  NutritionViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class NutritionViewModel {
    var selectedDate: Date = Date()
    var showAddMealSheet: Bool = false
    var activeMealForSheet: MealType = .breakfast

    func shiftDate(byDays days: Int) {
        if let updated = Calendar.current.date(byAdding: .day, value: days, to: selectedDate) {
            if updated <= Date() {
                selectedDate = updated
            }
        }
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    func recentHistoryDays(appState: AppState) -> [(date: Date, summary: DailyNutritionSummary)] {
        let calendar = Calendar.current
        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: Date()) else { return nil }
            return (day, appState.nutritionSummary(on: day))
        }
    }
}

//
//  WorkoutsViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class WorkoutsViewModel {
    var selectedCategory: WorkoutCategory? = nil
    var searchText: String = ""
    var activePlan: WorkoutPlan?
    var showCustomLogSheet = false

    var customTitle: String = ""
    var customCategory: WorkoutCategory = .cardio
    var customDurationMinutes: Int = 30
    var customNotes: String = ""

    func recommendedPlans(for profile: UserProfile?) -> [WorkoutPlan] {
        guard let goal = profile?.goal else { return WorkoutCatalog.plans }
        return WorkoutCatalog.plans.sorted {
            let firstMatches = $0.recommendedForGoals.contains(goal)
            let secondMatches = $1.recommendedForGoals.contains(goal)
            return (firstMatches ? 0 : 1) < (secondMatches ? 0 : 1)
        }
    }

    var filteredExercises: [ExerciseDefinition] {
        WorkoutCatalog.exercises.filter { exercise in
            let matchesCategory = selectedCategory == nil || exercise.category == selectedCategory
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = query.isEmpty
                || exercise.name.lowercased().contains(query)
                || exercise.targetMuscles.lowercased().contains(query)
            return matchesCategory && matchesQuery
        }
    }

    func estimatedCalories(category: WorkoutCategory, minutes: Int) -> Int {
        Int((category.estimatedCaloriesPerMinute * Double(max(minutes, 1))).rounded())
    }

    func logCustomWorkout(using appState: AppState) async {
        let title = customTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = title.isEmpty ? "\(customCategory.title) Session" : title
        let calories = estimatedCalories(category: customCategory, minutes: customDurationMinutes)

        let log = WorkoutLog(
            title: finalTitle,
            category: customCategory,
            durationMinutes: customDurationMinutes,
            caloriesBurned: calories,
            completedSets: 0,
            notes: customNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        await appState.logWorkout(log)
        customTitle = ""
        customNotes = ""
        showCustomLogSheet = false
    }
}

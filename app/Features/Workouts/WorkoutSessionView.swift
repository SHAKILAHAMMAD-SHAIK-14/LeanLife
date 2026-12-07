//
//  WorkoutSessionView.swift
//  LeanLife
//

import Combine
import SwiftUI

struct WorkoutSessionView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    let plan: WorkoutPlan
    @State private var completedExerciseIDs: Set<String> = []
    @State private var elapsedSeconds: Int = 0
    @State private var isRunning: Bool = true
    @State private var notes: String = ""

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: LeanLifeTheme.Spacing.lg) {
                    timerCard
                    exercisesChecklist
                    LeanLifeTextField(
                        title: "Session Notes (Optional)",
                        placeholder: "How did your energy feel?",
                        text: $notes,
                        systemImage: "note.text"
                    )
                    PrimaryForestButton(title: "Finish & Log Workout", systemImage: "checkmark.circle.fill") {
                        Task { await completeAndSave() }
                    }
                }
                .padding(LeanLifeTheme.Spacing.md)
            }
            .leanLifeScreenBackground()
            .navigationTitle(plan.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onReceive(timer) { _ in
                if isRunning {
                    elapsedSeconds += 1
                }
            }
        }
    }

    private var timerCard: some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            VStack(spacing: LeanLifeTheme.Spacing.md) {
                Text(formattedTime)
                    .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)

                Text("\(completedExerciseIDs.count) of \(plan.exercises.count) exercises completed")
                    .font(LeanLifeTheme.Typography.subheadline())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)

                HStack(spacing: LeanLifeTheme.Spacing.md) {
                    SecondarySageButton(
                        title: isRunning ? "Pause" : "Resume",
                        systemImage: isRunning ? "pause.fill" : "play.fill"
                    ) {
                        isRunning.toggle()
                    }
                }
            }
        }
    }

    private var exercisesChecklist: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(title: "Guided Exercises")
            ForEach(plan.exercises) { exercise in
                let done = completedExerciseIDs.contains(exercise.id)
                Button {
                    if done {
                        completedExerciseIDs.remove(exercise.id)
                    } else {
                        completedExerciseIDs.insert(exercise.id)
                    }
                } label: {
                    LeanLifeCard(backgroundColor: done ? LeanLifeTheme.Colors.surface : LeanLifeTheme.Colors.surfaceElevated) {
                        HStack(alignment: .top, spacing: LeanLifeTheme.Spacing.sm) {
                            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                .font(.title2)
                                .foregroundStyle(done ? LeanLifeTheme.Colors.forestGreen : LeanLifeTheme.Colors.textSecondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(exercise.name)
                                    .font(LeanLifeTheme.Typography.cardTitle())
                                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                                Text("\(exercise.defaultSets) sets • \(exercise.defaultReps) • \(exercise.targetMuscles)")
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                Text(exercise.instructions)
                                    .font(LeanLifeTheme.Typography.caption())
                                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                            }
                        }
                    }
                }
                .buttonStyle(ScalePressButtonStyle())
            }
        }
    }

    private var formattedTime: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    private func completeAndSave() async {
        let activeMinutes = max(plan.estimatedMinutes, max(1, elapsedSeconds / 60))
        let totalSets = plan.exercises.filter { completedExerciseIDs.contains($0.id) }.reduce(0) { $0 + $1.defaultSets }
        let estimatedBurn = Int((plan.category.estimatedCaloriesPerMinute * Double(activeMinutes)).rounded())

        let log = WorkoutLog(
            title: plan.title,
            category: plan.category,
            durationMinutes: activeMinutes,
            caloriesBurned: max(estimatedBurn, plan.estimatedCalories),
            completedSets: totalSets,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        await appState.logWorkout(log)
        dismiss()
    }
}

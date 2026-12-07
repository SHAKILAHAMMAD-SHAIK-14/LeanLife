//
//  WorkoutsView.swift
//  LeanLife
//

import SwiftUI

struct WorkoutsView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = WorkoutsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: LeanLifeTheme.Spacing.lg) {
                    weeklyActivityStats
                    personalizedPlansSection
                    exerciseLibrarySection
                    activityHistorySection
                }
                .padding(.horizontal, LeanLifeTheme.Spacing.md)
                .padding(.bottom, LeanLifeTheme.Spacing.xxl)
            }
            .leanLifeScreenBackground()
            .navigationTitle("Workouts")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showCustomLogSheet = true
                    } label: {
                        Label("Log Workout", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $viewModel.activePlan) { plan in
                WorkoutSessionView(plan: plan)
            }
            .sheet(isPresented: $viewModel.showCustomLogSheet) {
                customWorkoutSheet
            }
        }
    }

    private var weeklyActivityStats: some View {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recent = (appState.snapshot?.workoutLogs ?? []).filter { $0.performedAt >= weekAgo }
        let totalMinutes = recent.reduce(0) { $0 + $1.durationMinutes }
        let totalBurned = recent.reduce(0) { $0 + $1.caloriesBurned }

        return HStack(spacing: LeanLifeTheme.Spacing.sm) {
            MetricSummaryCard(
                title: "7-Day Sessions",
                value: "\(recent.count)",
                subtitle: "Workouts logged",
                systemImage: "checkmark.seal.fill",
                accentColor: LeanLifeTheme.Colors.forestGreen
            )
            MetricSummaryCard(
                title: "Active Minutes",
                value: "\(totalMinutes) m",
                subtitle: "\(totalBurned) kcal burned",
                systemImage: "flame.fill",
                accentColor: LeanLifeTheme.Colors.success
            )
        }
    }

    private var personalizedPlansSection: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(
                title: "Personalized Plans",
                subtitle: "Matched to your \(appState.profile?.goal.title ?? "wellness") goal"
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: LeanLifeTheme.Spacing.sm) {
                    ForEach(viewModel.recommendedPlans(for: appState.profile)) { plan in
                        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
                            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                                HStack {
                                    Image(systemName: plan.category.icon)
                                        .foregroundStyle(.white)
                                        .frame(width: 34, height: 34)
                                        .background(LeanLifeTheme.Colors.forestGreen, in: Circle())
                                    Spacer()
                                    Text(plan.difficulty.title)
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(LeanLifeTheme.Colors.sageGreen.opacity(0.35), in: Capsule())
                                }

                                Text(plan.title)
                                    .font(LeanLifeTheme.Typography.cardTitle())
                                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                                    .lineLimit(2)

                                Text(plan.subtitle)
                                    .font(LeanLifeTheme.Typography.caption())
                                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                                    .lineLimit(2)

                                HStack {
                                    Text("\(plan.estimatedMinutes) min • ~\(plan.estimatedCalories) kcal")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                    Spacer()
                                }

                                PrimaryForestButton(title: "Start Session", systemImage: "play.fill") {
                                    viewModel.activePlan = plan
                                }
                            }
                        }
                        .frame(width: 265)
                    }
                }
            }
        }
    }

    private var exerciseLibrarySection: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(title: "Exercise Library", subtitle: "Browse by movement type")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: LeanLifeTheme.Spacing.xs) {
                    LeanLifeChipButton(title: "All", isSelected: viewModel.selectedCategory == nil) {
                        viewModel.selectedCategory = nil
                    }
                    ForEach(WorkoutCategory.allCases) { category in
                        LeanLifeChipButton(
                            title: category.title,
                            systemImage: category.icon,
                            isSelected: viewModel.selectedCategory == category
                        ) {
                            viewModel.selectedCategory = category
                        }
                    }
                }
            }

            ForEach(viewModel.filteredExercises) { exercise in
                LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(exercise.name)
                                .font(LeanLifeTheme.Typography.cardTitle())
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                            Spacer()
                            Text(exercise.difficulty.title)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(LeanLifeTheme.Colors.surface, in: Capsule())
                        }
                        Text("\(exercise.targetMuscles) • \(exercise.defaultSets)x \(exercise.defaultReps)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                        Text(exercise.instructions)
                            .font(LeanLifeTheme.Typography.caption())
                            .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    }
                }
            }
        }
    }

    private var activityHistorySection: some View {
        let logs = appState.snapshot?.workoutLogs ?? []

        return VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(title: "Activity History", subtitle: "Your recent logged workouts")

            if logs.isEmpty {
                EmptyStateCard(
                    systemImage: "figure.walk.motion",
                    title: "No Workouts Logged Yet",
                    message: "Start a guided plan above or tap + to log any walk, run, or gym session.",
                    actionTitle: "Log Custom Workout"
                ) {
                    viewModel.showCustomLogSheet = true
                }
            } else {
                ForEach(logs.prefix(15)) { log in
                    LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
                        HStack(spacing: LeanLifeTheme.Spacing.sm) {
                            Image(systemName: log.category.icon)
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(LeanLifeTheme.Colors.forestGreen, in: Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(log.title)
                                    .font(LeanLifeTheme.Typography.cardTitle())
                                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                                Text("\(log.durationMinutes) min • \(log.caloriesBurned) kcal • \(log.performedAt.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                Task { await appState.deleteWorkout(id: log.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.error)
                            }
                        }
                    }
                }
            }
        }
    }

    private var customWorkoutSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: LeanLifeTheme.Spacing.md) {
                    LeanLifeTextField(
                        title: "Workout Title",
                        placeholder: "e.g. Evening Brisk Walk",
                        text: $viewModel.customTitle,
                        systemImage: "figure.run"
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Category")
                            .font(LeanLifeTheme.Typography.caption())
                            .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        Picker("Category", selection: $viewModel.customCategory) {
                            ForEach(WorkoutCategory.allCases) { category in
                                Text(category.title).tag(category)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    LeanLifeCard {
                        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
                            HStack {
                                Text("Duration")
                                    .font(LeanLifeTheme.Typography.cardTitle())
                                Spacer()
                                Text("\(viewModel.customDurationMinutes) min")
                                    .font(LeanLifeTheme.Typography.metricMedium())
                                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            }
                            Stepper("Duration", value: $viewModel.customDurationMinutes, in: 5...180, step: 5)
                                .labelsHidden()
                            Text("Estimated burn: ~\(viewModel.estimatedCalories(category: viewModel.customCategory, minutes: viewModel.customDurationMinutes)) kcal")
                                .font(LeanLifeTheme.Typography.caption())
                                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        }
                    }

                    LeanLifeTextField(
                        title: "Notes (Optional)",
                        placeholder: "Felt steady and energized",
                        text: $viewModel.customNotes,
                        systemImage: "note.text"
                    )

                    PrimaryForestButton(title: "Save Workout", systemImage: "checkmark") {
                        Task { await viewModel.logCustomWorkout(using: appState) }
                    }
                }
                .padding(LeanLifeTheme.Spacing.lg)
            }
            .leanLifeScreenBackground()
            .navigationTitle("Log Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.showCustomLogSheet = false }
                }
            }
        }
    }
}

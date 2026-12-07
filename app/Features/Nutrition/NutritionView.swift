//
//  NutritionView.swift
//  LeanLife
//

import SwiftUI

struct NutritionView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = NutritionViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                if let profile = appState.profile {
                    let summary = appState.nutritionSummary(on: viewModel.selectedDate)

                    VStack(spacing: LeanLifeTheme.Spacing.lg) {
                        dateNavigator
                        dailyOverviewCard(profile: profile, summary: summary)

                        ForEach(MealType.allCases) { meal in
                            mealSectionCard(meal: meal, entries: summary.entries(for: meal))
                        }

                        nutritionHistoryCard(profile: profile)
                    }
                    .padding(.horizontal, LeanLifeTheme.Spacing.md)
                    .padding(.bottom, LeanLifeTheme.Spacing.xxl)
                }
            }
            .leanLifeScreenBackground()
            .navigationTitle("Nutrition")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.activeMealForSheet = .lunch
                        viewModel.showAddMealSheet = true
                    } label: {
                        Label("Log Food", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddMealSheet) {
                AddMealSheet(initialMeal: viewModel.activeMealForSheet, targetDate: viewModel.selectedDate)
            }
        }
    }

    private var dateNavigator: some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            HStack {
                Button {
                    viewModel.shiftDate(byDays: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel("Previous day")

                Spacer()

                VStack(spacing: 2) {
                    Text(viewModel.isToday ? "Today" : viewModel.selectedDate.formatted(.dateTime.weekday(.wide)))
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    Text(viewModel.selectedDate.formatted(date: .abbreviated, time: .omitted))
                        .font(LeanLifeTheme.Typography.caption())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }

                Spacer()

                Button {
                    viewModel.shiftDate(byDays: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .frame(width: 36, height: 36)
                }
                .disabled(viewModel.isToday)
                .opacity(viewModel.isToday ? 0.35 : 1)
                .accessibilityLabel("Next day")
            }
        }
    }

    private func dailyOverviewCard(profile: UserProfile, summary: DailyNutritionSummary) -> some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Calories Consumed")
                            .font(LeanLifeTheme.Typography.caption())
                            .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        Text("\(summary.totalCalories) / \(profile.dailyCalorieTarget) kcal")
                            .font(LeanLifeTheme.Typography.metricMedium())
                            .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    }
                    Spacer()
                    let remaining = profile.remainingFoodCalories(consumed: summary.totalCalories)
                    Text("\(remaining) left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(LeanLifeTheme.Colors.surface, in: Capsule())
                }

                MacroBarView(
                    label: "Protein",
                    currentGrams: summary.totalProtein,
                    targetGrams: profile.macroTargets.proteinGrams,
                    color: LeanLifeTheme.Colors.protein
                )
                MacroBarView(
                    label: "Carbohydrates",
                    currentGrams: summary.totalCarbs,
                    targetGrams: profile.macroTargets.carbsGrams,
                    color: LeanLifeTheme.Colors.carbs
                )
                MacroBarView(
                    label: "Healthy Fats",
                    currentGrams: summary.totalFat,
                    targetGrams: profile.macroTargets.fatGrams,
                    color: LeanLifeTheme.Colors.fat
                )
            }
        }
    }

    private func mealSectionCard(meal: MealType, entries: [FoodEntry]) -> some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                HStack {
                    Label(meal.title, systemImage: meal.icon)
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    Spacer()
                    let subtotal = entries.reduce(0) { $0 + $1.calories }
                    Text("\(subtotal) kcal")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    Button {
                        viewModel.activeMealForSheet = meal
                        viewModel.showAddMealSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    .accessibilityLabel("Add food to \(meal.title)")
                }

                if entries.isEmpty {
                    Text("No foods logged for \(meal.title.lowercased()) yet.")
                        .font(LeanLifeTheme.Typography.caption())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        .padding(.vertical, 4)
                } else {
                    ForEach(entries) { entry in
                        Divider()
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.name)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                                Text("\(entry.servingDescription) • P \(Int(entry.proteinGrams))g • C \(Int(entry.carbsGrams))g • F \(Int(entry.fatGrams))g")
                                    .font(.caption2)
                                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                            }
                            Spacer()
                            Text("\(entry.calories) kcal")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                            Button(role: .destructive) {
                                Task { await appState.deleteFoodEntry(id: entry.id) }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.error)
                            }
                            .padding(.leading, 6)
                            .accessibilityLabel("Delete \(entry.name)")
                        }
                    }
                }
            }
        }
    }

    private func nutritionHistoryCard(profile: UserProfile) -> some View {
        let history = viewModel.recentHistoryDays(appState: appState)
        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                SectionHeaderView(title: "7-Day Nutrition History", subtitle: "Tap any day to inspect")
                ForEach(history, id: \.date) { item in
                    Button {
                        viewModel.selectedDate = item.date
                    } label: {
                        HStack {
                            Text(item.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                                .font(LeanLifeTheme.Typography.subheadline())
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                            Spacer()
                            Text("\(item.summary.totalCalories) kcal")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(
                                    item.summary.totalCalories == 0
                                        ? LeanLifeTheme.Colors.textSecondary
                                        : (item.summary.totalCalories <= profile.dailyCalorieTarget + 100
                                            ? LeanLifeTheme.Colors.forestGreen
                                            : LeanLifeTheme.Colors.warning)
                                )
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }
}

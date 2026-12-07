//
//  DashboardView.swift
//  LeanLife
//

import SwiftUI

struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                if let profile = appState.profile {
                    let nutrition = appState.nutritionSummary(on: Date())
                    let burned = appState.caloriesBurned(on: Date())
                    let water = appState.waterIntake(on: Date())
                    let todayWorkouts = appState.workouts(on: Date())

                    VStack(spacing: LeanLifeTheme.Spacing.lg) {
                        headerGreeting(profile: profile)
                        calorieHeroCard(profile: profile, consumed: nutrition.totalCalories, burned: burned)
                        quickActionsStrip
                        hydrationCard(profile: profile, currentWaterMl: water)
                        twoColumnSummary(profile: profile, workouts: todayWorkouts, burned: burned)
                        mealSummaryCard(profile: profile, nutrition: nutrition)
                        motivationalCard
                    }
                    .padding(.horizontal, LeanLifeTheme.Spacing.md)
                    .padding(.bottom, LeanLifeTheme.Spacing.xxl)
                }
            }
            .leanLifeScreenBackground()
            .navigationTitle("LeanLife")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showProfileSheet = true
                    } label: {
                        avatarIcon
                    }
                    .accessibilityLabel("Profile and Settings")
                }
            }
            .sheet(isPresented: $viewModel.showProfileSheet) {
                ProfileSettingsView()
            }
            .sheet(isPresented: $viewModel.showQuickMealSheet) {
                AddMealSheet(initialMeal: .lunch)
            }
            .sheet(isPresented: $viewModel.showQuickWeightSheet) {
                quickWeightSheet
            }
            .sheet(isPresented: $viewModel.showCalorieBreakdownSheet) {
                if let profile = appState.profile {
                    CalorieTargetBreakdownSheet(profile: profile)
                }
            }
        }
    }

    private var avatarIcon: some View {
        Group {
            if let data = appState.profile?.avatarData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 34, height: 34)
                    .clipShape(Circle())
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .font(.title3)
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
            }
        }
    }

    private func headerGreeting(profile: UserProfile) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                Text("\(viewModel.greetingPrefix()), \(profile.firstName)")
                    .font(LeanLifeTheme.Typography.screenTitle())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
            }
            Spacer()
            Text(profile.goal.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(LeanLifeTheme.Colors.surface, in: Capsule())
        }
        .padding(.top, LeanLifeTheme.Spacing.xs)
    }

    private func calorieHeroCard(profile: UserProfile, consumed: Int, burned: Int) -> some View {
        let budget = profile.dailyCalorieTarget
        let remaining = profile.remainingFoodCalories(consumed: consumed)
        let progress = budget > 0 ? Double(consumed) / Double(budget) : 0

        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            VStack(spacing: LeanLifeTheme.Spacing.md) {
                HStack(spacing: LeanLifeTheme.Spacing.lg) {
                    ProgressRingView(
                        progress: progress,
                        lineWidth: 13,
                        progressColor: consumed > budget ? LeanLifeTheme.Colors.warning : LeanLifeTheme.Colors.forestGreen,
                        centerTopText: "\(remaining)",
                        centerBottomText: "kcal left"
                    )
                    .frame(width: 122, height: 122)

                    VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                        HStack(alignment: .top, spacing: 6) {
                            calorieStatRow(title: "Daily Target", value: "\(profile.dailyCalorieTarget) kcal", icon: "target", tint: LeanLifeTheme.Colors.forestGreen)
                            Spacer(minLength: 4)
                            Button {
                                viewModel.showCalorieBreakdownSheet = true
                            } label: {
                                Label("How is this calculated?", systemImage: "questionmark.circle")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(LeanLifeTheme.Colors.forestGreen.opacity(0.1), in: Capsule())
                            }
                            .accessibilityLabel("How is this calorie target calculated?")
                        }
                        calorieStatRow(title: "Consumed", value: "\(consumed) kcal", icon: "fork.knife", tint: LeanLifeTheme.Colors.carbs)
                        calorieStatRow(title: "Workout Burn (Separate)", value: "\(burned) kcal", icon: "flame.fill", tint: LeanLifeTheme.Colors.success)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                let summary = appState.nutritionSummary(on: Date())
                HStack(spacing: LeanLifeTheme.Spacing.md) {
                    MacroBarView(
                        label: "Protein",
                        currentGrams: summary.totalProtein,
                        targetGrams: profile.macroTargets.proteinGrams,
                        color: LeanLifeTheme.Colors.protein
                    )
                    MacroBarView(
                        label: "Carbs",
                        currentGrams: summary.totalCarbs,
                        targetGrams: profile.macroTargets.carbsGrams,
                        color: LeanLifeTheme.Colors.carbs
                    )
                    MacroBarView(
                        label: "Fat",
                        currentGrams: summary.totalFat,
                        targetGrams: profile.macroTargets.fatGrams,
                        color: LeanLifeTheme.Colors.fat
                    )
                }
            }
        }
    }

    private func calorieStatRow(title: String, value: String, icon: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 22, height: 22)
                .background(tint.opacity(0.14), in: Circle())
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
            }
        }
    }

    private var quickActionsStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                LeanLifeChipButton(title: "Log Meal", systemImage: "plus.circle.fill", isSelected: true) {
                    viewModel.showQuickMealSheet = true
                }
                LeanLifeChipButton(title: "Log Weight", systemImage: "scalemass.fill", isSelected: false) {
                    if let profile = appState.profile {
                        let value = profile.useImperialUnits ? profile.currentWeightKg * 2.20462 : profile.currentWeightKg
                        viewModel.quickWeightInput = String(format: "%.1f", value)
                    }
                    viewModel.weightError = nil
                    viewModel.showQuickWeightSheet = true
                }
                LeanLifeChipButton(title: "Workouts", systemImage: "figure.run", isSelected: false) {
                    appState.selectedTab = .workouts
                }
                LeanLifeChipButton(title: "Ask Coach", systemImage: "sparkles", isSelected: false) {
                    appState.selectedTab = .coach
                }
            }
        }
    }

    private func hydrationCard(profile: UserProfile, currentWaterMl: Int) -> some View {
        let ratio = min(1.0, Double(currentWaterMl) / Double(max(profile.dailyWaterGoalMl, 1)))

        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                HStack {
                    Label("Daily Water Intake", systemImage: "drop.fill")
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.hydration)
                    Spacer()
                    Text("\(currentWaterMl) / \(profile.dailyWaterGoalMl) ml")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(LeanLifeTheme.Colors.hydration.opacity(0.15))
                        Capsule()
                            .fill(LeanLifeTheme.Colors.hydration)
                            .frame(width: geo.size.width * ratio)
                            .animation(.easeOut(duration: 0.4), value: ratio)
                    }
                }
                .frame(height: 10)

                HStack(spacing: LeanLifeTheme.Spacing.sm) {
                    Button {
                        Task { await appState.addWater(amountMl: -250) }
                    } label: {
                        Label("-250 ml", systemImage: "minus")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(LeanLifeTheme.Colors.surface, in: Capsule())
                    }
                    .disabled(currentWaterMl <= 0)

                    Spacer()

                    Button {
                        Task { await appState.addWater(amountMl: 250) }
                    } label: {
                        Label("+250 ml", systemImage: "plus")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(LeanLifeTheme.Colors.hydration, in: Capsule())
                    }

                    Button {
                        Task { await appState.addWater(amountMl: 500) }
                    } label: {
                        Label("+500 ml", systemImage: "plus")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(LeanLifeTheme.Colors.hydration)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(LeanLifeTheme.Colors.hydration.opacity(0.12), in: Capsule())
                    }
                }
            }
        }
    }

    private func twoColumnSummary(profile: UserProfile, workouts: [WorkoutLog], burned: Int) -> some View {
        HStack(spacing: LeanLifeTheme.Spacing.sm) {
            let weightValue = profile.privacySettings.hideWeightOnDashboard
                ? "Hidden"
                : profile.formattedWeight(profile.currentWeightKg)
            let delta = profile.currentWeightKg - profile.targetWeightKg
            let subtitle: String = {
                if profile.privacySettings.hideWeightOnDashboard {
                    return "Tap Progress to view"
                }
                if abs(delta) < 0.2 { return "At target weight" }
                return "\(profile.formattedWeight(abs(delta))) to goal"
            }()

            MetricSummaryCard(
                title: "Weight Progress",
                value: weightValue,
                subtitle: subtitle,
                systemImage: "scalemass.fill",
                accentColor: LeanLifeTheme.Colors.forestGreen
            )
            .onTapGesture {
                appState.selectedTab = .progress
            }

            let totalMinutes = workouts.reduce(0) { $0 + $1.durationMinutes }
            MetricSummaryCard(
                title: "Today's Activity",
                value: workouts.isEmpty ? "0 min" : "\(totalMinutes) min",
                subtitle: workouts.isEmpty ? "Start a quick session" : "\(workouts.count) workout • \(burned) kcal",
                systemImage: "figure.run",
                accentColor: LeanLifeTheme.Colors.success
            )
            .onTapGesture {
                appState.selectedTab = .workouts
            }
        }
    }

    private func mealSummaryCard(profile: UserProfile, nutrition: DailyNutritionSummary) -> some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                SectionHeaderView(
                    title: "Meal Summary",
                    subtitle: "\(nutrition.entries.count) item(s) logged today",
                    actionTitle: "View All"
                ) {
                    appState.selectedTab = .nutrition
                }

                ForEach(MealType.allCases) { meal in
                    HStack {
                        Image(systemName: meal.icon)
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            .frame(width: 24)
                        Text(meal.title)
                            .font(LeanLifeTheme.Typography.subheadline())
                            .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                        Spacer()
                        let cals = nutrition.calories(for: meal)
                        Text(cals > 0 ? "\(cals) kcal" : "Not logged")
                            .font(.subheadline.weight(cals > 0 ? .semibold : .regular))
                            .foregroundStyle(cals > 0 ? LeanLifeTheme.Colors.textPrimary : LeanLifeTheme.Colors.textSecondary)
                    }
                    if meal != .snack {
                        Divider()
                    }
                }
            }
        }
    }

    private var motivationalCard: some View {
        let insight = viewModel.motivationalInsight(appState: appState)
        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            HStack(alignment: .top, spacing: LeanLifeTheme.Spacing.sm) {
                Image(systemName: insight.icon)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(LeanLifeTheme.heroGradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(insight.title)
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    Text(insight.message)
                        .font(LeanLifeTheme.Typography.subheadline())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
            }
        }
    }

    private var quickWeightSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                if let error = viewModel.weightError {
                    StatusBannerView(style: .error, message: error) {
                        viewModel.weightError = nil
                    }
                }

                let unitLabel = (appState.profile?.useImperialUnits == true) ? "lb" : "kg"
                LeanLifeTextField(
                    title: "Current Weight (\(unitLabel))",
                    placeholder: "e.g. 72.5",
                    text: $viewModel.quickWeightInput,
                    systemImage: "scalemass.fill",
                    keyboardType: .decimalPad
                )

                LeanLifeTextField(
                    title: "Optional Note",
                    placeholder: "Morning check-in",
                    text: $viewModel.quickWeightNote,
                    systemImage: "note.text"
                )

                PrimaryForestButton(title: "Save Weight Log", systemImage: "checkmark") {
                    Task {
                        if await viewModel.saveQuickWeight(appState: appState) {
                            viewModel.showQuickWeightSheet = false
                        }
                    }
                }

                Spacer()
            }
            .padding(LeanLifeTheme.Spacing.lg)
            .leanLifeScreenBackground()
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.showQuickWeightSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

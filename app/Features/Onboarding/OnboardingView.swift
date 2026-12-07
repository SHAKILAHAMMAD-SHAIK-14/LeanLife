//
//  OnboardingView.swift
//  LeanLife
//

import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: OnboardingViewModel
    @State private var showCalorieBreakdown = false

    init(initialProfile: UserProfile) {
        _viewModel = State(initialValue: OnboardingViewModel(profile: initialProfile))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressHeader
                    .padding(.horizontal, LeanLifeTheme.Spacing.lg)
                    .padding(.top, LeanLifeTheme.Spacing.sm)

                ScrollView {
                    VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
                        if let error = viewModel.errorMessage {
                            StatusBannerView(style: .error, message: error) {
                                viewModel.errorMessage = nil
                            }
                        }

                        stepContent
                    }
                    .padding(LeanLifeTheme.Spacing.lg)
                }
                .scrollDismissesKeyboard(.interactively)

                bottomBar
                    .padding(LeanLifeTheme.Spacing.lg)
                    .background(LeanLifeTheme.Colors.background)
            }
            .leanLifeScreenBackground()
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showCalorieBreakdown) {
                CalorieTargetBreakdownSheet(profile: viewModel.draftProfile)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.currentStep != .basics {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                viewModel.goBack()
                            }
                        } label: {
                            Label("Back", systemImage: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign Out") {
                        appState.signOut()
                    }
                    .font(.subheadline)
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
            }
        }
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Step \(viewModel.currentStep.rawValue + 1) of \(OnboardingViewModel.Step.allCases.count)")
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                Spacer()
                Text(viewModel.currentStep.title)
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(LeanLifeTheme.Colors.surface)
                    Capsule()
                        .fill(LeanLifeTheme.Colors.forestGreen)
                        .frame(width: geo.size.width * viewModel.progressFraction)
                        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: viewModel.progressFraction)
                }
            }
            .frame(height: 8)
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.currentStep {
        case .basics:
            basicsStep
        case .bodyMetrics:
            bodyMetricsStep
        case .goal:
            goalStep
        case .activity:
            activityStep
        case .dietAndReview:
            dietAndReviewStep
        }
    }

    private var basicsStep: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
            stepHeading(
                title: "Let's personalize your profile",
                subtitle: "We use your age and physiology only to estimate safe daily energy needs."
            )

            LeanLifeTextField(
                title: "Preferred Name",
                placeholder: "Your name",
                text: $viewModel.draftProfile.fullName,
                systemImage: "person.fill",
                textContentType: .name,
                autocapitalization: .words
            )

            LeanLifeCard {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                    HStack {
                        Text("Age")
                            .font(LeanLifeTheme.Typography.cardTitle())
                        Spacer()
                        Text("\(viewModel.draftProfile.age) yrs")
                            .font(LeanLifeTheme.Typography.metricMedium())
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Stepper("Adjust Age", value: $viewModel.draftProfile.age, in: 16...95)
                        .labelsHidden()
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.draftProfile.age) },
                            set: { viewModel.draftProfile.age = Int($0.rounded()) }
                        ),
                        in: 16...90,
                        step: 1
                    )
                    .tint(LeanLifeTheme.Colors.forestGreen)
                }
            }

            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
                Text("Biological Reference (for BMR calculation)")
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)

                ForEach(BiologicalSex.allCases) { option in
                    selectionRow(
                        title: option.title,
                        subtitle: nil,
                        icon: "person.text.rectangle",
                        isSelected: viewModel.draftProfile.sex == option
                    ) {
                        viewModel.draftProfile.sex = option
                    }
                }
            }
        }
    }

    private var bodyMetricsStep: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
            stepHeading(
                title: "Measurements & Target",
                subtitle: "Choose metric or imperial units—you can adjust this anytime in Profile."
            )

            Picker("Units", selection: $viewModel.draftProfile.useImperialUnits) {
                Text("Metric (kg / cm)").tag(false)
                Text("Imperial (lb / ft)").tag(true)
            }
            .pickerStyle(.segmented)

            LeanLifeCard {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                    HStack {
                        Text("Height")
                            .font(LeanLifeTheme.Typography.cardTitle())
                        Spacer()
                        Text(viewModel.draftProfile.formattedHeight())
                            .font(LeanLifeTheme.Typography.metricMedium())
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Slider(value: $viewModel.draftProfile.heightCm, in: 130...220, step: 1)
                        .tint(LeanLifeTheme.Colors.forestGreen)
                }
            }

            LeanLifeCard {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                    HStack {
                        Text("Current Weight")
                            .font(LeanLifeTheme.Typography.cardTitle())
                        Spacer()
                        Text(viewModel.draftProfile.formattedWeight(viewModel.draftProfile.currentWeightKg))
                            .font(LeanLifeTheme.Typography.metricMedium())
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Slider(value: $viewModel.draftProfile.currentWeightKg, in: 35...200, step: 0.5)
                        .tint(LeanLifeTheme.Colors.forestGreen)
                }
            }

            LeanLifeCard {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                    HStack {
                        Text("Target Weight")
                            .font(LeanLifeTheme.Typography.cardTitle())
                        Spacer()
                        Text(viewModel.draftProfile.formattedWeight(viewModel.draftProfile.targetWeightKg))
                            .font(LeanLifeTheme.Typography.metricMedium())
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Slider(value: $viewModel.draftProfile.targetWeightKg, in: 35...180, step: 0.5)
                        .tint(LeanLifeTheme.Colors.forestGreen)
                }
            }

            if let note = viewModel.safetyWeightDeltaNote {
                StatusBannerView(style: .info, message: note)
            }
        }
    }

    private var goalStep: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
            stepHeading(
                title: "What is your primary goal?",
                subtitle: "Your daily calorie target adapts gently to avoid crash dieting."
            )

            ForEach(FitnessGoal.allCases) { goal in
                selectionRow(
                    title: goal.title,
                    subtitle: goal.subtitle,
                    icon: goal.icon,
                    isSelected: viewModel.draftProfile.goal == goal
                ) {
                    viewModel.draftProfile.goal = goal
                }
            }
        }
    }

    private var activityStep: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
            stepHeading(
                title: "How active is a typical week?",
                subtitle: "Choose your usual baseline—logged workouts are tracked separately so exercise isn't double-counted."
            )

            ForEach(ActivityLevel.allCases) { level in
                selectionRow(
                    title: level.title,
                    subtitle: level.subtitle,
                    icon: "figure.walk",
                    isSelected: viewModel.draftProfile.activityLevel == level
                ) {
                    viewModel.draftProfile.activityLevel = level
                }
            }
        }
    }

    private var dietAndReviewStep: some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.lg) {
            stepHeading(
                title: "Dietary style & daily plan",
                subtitle: "Select your eating style to tune protein, carb, and healthy fat targets."
            )

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(DietaryPreference.allCases) { pref in
                    LeanLifeChipButton(
                        title: pref.title,
                        isSelected: viewModel.draftProfile.dietaryPreference == pref
                    ) {
                        viewModel.draftProfile.dietaryPreference = pref
                    }
                }
            }

            LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
                VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("DAILY CALORIE TARGET")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            Text("\(viewModel.draftProfile.dailyCalorieTarget) kcal / day")
                                .font(LeanLifeTheme.Typography.metricLarge())
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                        }
                        Spacer()
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }

                    let macros = viewModel.draftProfile.macroTargets
                    HStack(spacing: LeanLifeTheme.Spacing.md) {
                        macroBadge(label: "Protein", grams: macros.proteinGrams, color: LeanLifeTheme.Colors.protein)
                        macroBadge(label: "Carbs", grams: macros.carbsGrams, color: LeanLifeTheme.Colors.carbs)
                        macroBadge(label: "Fat", grams: macros.fatGrams, color: LeanLifeTheme.Colors.fat)
                    }

                    Text("Maintenance (TDEE): \(Int(viewModel.draftProfile.estimatedTDEE.rounded())) kcal • Goal: \(viewModel.draftProfile.goal.adjustmentDisplayText) • Water: \(viewModel.draftProfile.dailyWaterGoalMl) ml")
                        .font(LeanLifeTheme.Typography.caption())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)

                    Button {
                        showCalorieBreakdown = true
                    } label: {
                        Label("How this target is calculated", systemImage: "info.circle")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                }
            }
        }
    }

    private func macroBadge(label: String, grams: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            Text("\(Int(grams)) g")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(LeanLifeTheme.Colors.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func stepHeading(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(LeanLifeTheme.Typography.screenTitle())
                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
            Text(subtitle)
                .font(LeanLifeTheme.Typography.subheadline())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
        }
    }

    private func selectionRow(
        title: String,
        subtitle: String?,
        icon: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: LeanLifeTheme.Spacing.sm) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : LeanLifeTheme.Colors.forestGreen)
                    .frame(width: 36, height: 36)
                    .background(
                        isSelected ? LeanLifeTheme.Colors.solidAccent : LeanLifeTheme.Colors.sageGreen.opacity(0.24),
                        in: Circle()
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(LeanLifeTheme.Typography.caption())
                            .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    }
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? LeanLifeTheme.Colors.forestGreen : LeanLifeTheme.Colors.textSecondary)
            }
            .padding(LeanLifeTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(isSelected ? LeanLifeTheme.Colors.surface : LeanLifeTheme.Colors.surfaceElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .stroke(isSelected ? LeanLifeTheme.Colors.forestGreen : LeanLifeTheme.Colors.border, lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(ScalePressButtonStyle())
    }

    private var bottomBar: some View {
        Group {
            if viewModel.isLastStep {
                PrimaryForestButton(
                    title: "Start My LeanLife Journey",
                    systemImage: "checkmark",
                    isLoading: viewModel.isSaving
                ) {
                    Task { await viewModel.finishOnboarding(using: appState) }
                }
            } else {
                PrimaryForestButton(
                    title: "Continue",
                    systemImage: "arrow.right",
                    isDisabled: viewModel.currentStep == .basics && viewModel.draftProfile.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.goNext()
                    }
                }
            }
        }
    }
}

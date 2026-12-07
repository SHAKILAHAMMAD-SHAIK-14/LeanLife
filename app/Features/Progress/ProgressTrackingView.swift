//
//  ProgressTrackingView.swift
//  LeanLife
//

import SwiftUI

struct ProgressTrackingView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = ProgressViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                if let profile = appState.profile {
                    let report = viewModel.periodReport(appState: appState)

                    VStack(spacing: LeanLifeTheme.Spacing.lg) {
                        Picker("Timeframe", selection: $viewModel.selectedTimeframe) {
                            ForEach(ProgressTimeframe.allCases) { tf in
                                Text(tf.title).tag(tf)
                            }
                        }
                        .pickerStyle(.segmented)

                        goalProgressCard(profile: profile)
                        weightChartCard(profile: profile)
                        calorieChartCard(profile: profile)
                        periodReportGrid(profile: profile, report: report)
                        weightHistorySection(profile: profile)
                    }
                    .padding(.horizontal, LeanLifeTheme.Spacing.md)
                    .padding(.bottom, LeanLifeTheme.Spacing.xxl)
                }
            }
            .leanLifeScreenBackground()
            .navigationTitle("Progress")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if let profile = appState.profile {
                            let val = profile.useImperialUnits ? profile.currentWeightKg * 2.20462 : profile.currentWeightKg
                            viewModel.weightInput = String(format: "%.1f", val)
                        }
                        viewModel.errorMessage = nil
                        viewModel.showLogWeightSheet = true
                    } label: {
                        Label("Log Weight", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showLogWeightSheet) {
                logWeightSheet
            }
        }
    }

    private func goalProgressCard(profile: UserProfile) -> some View {
        let completion = viewModel.goalCompletionProgress(profile: profile)
        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surface) {
            HStack(spacing: LeanLifeTheme.Spacing.lg) {
                ProgressRingView(
                    progress: completion,
                    lineWidth: 11,
                    centerTopText: "\(Int((completion * 100).rounded()))%",
                    centerBottomText: "to goal"
                )
                .frame(width: 96, height: 96)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Goal Progress")
                        .font(LeanLifeTheme.Typography.cardTitle())
                        .foregroundStyle(LeanLifeTheme.Colors.textPrimary)

                    HStack(spacing: LeanLifeTheme.Spacing.md) {
                        metricColumn(label: "Start", value: profile.formattedWeight(profile.startingWeightKg))
                        metricColumn(label: "Current", value: profile.formattedWeight(profile.currentWeightKg))
                        metricColumn(label: "Target", value: profile.formattedWeight(profile.targetWeightKg))
                    }

                    Text(String(format: "BMI %.1f • %@", profile.bmi, profile.goal.title))
                        .font(.caption)
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
            }
        }
    }

    private func metricColumn(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
        }
    }

    private func weightChartCard(profile: UserProfile) -> some View {
        let points = viewModel.weightChartPoints(appState: appState)
        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                SectionHeaderView(
                    title: "Weight Trend",
                    subtitle: "\(viewModel.selectedTimeframe.title) view"
                )
                WeightTrendChart(
                    entries: points,
                    targetWeightKg: profile.targetWeightKg,
                    useImperial: profile.useImperialUnits
                )
            }
        }
    }

    private func calorieChartCard(profile: UserProfile) -> some View {
        let points = viewModel.weeklyCaloriePoints(appState: appState)
        return LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
                SectionHeaderView(
                    title: "7-Day Energy Balance",
                    subtitle: "Intake vs. workout burn (target \(profile.dailyCalorieTarget) kcal)"
                )
                CalorieBalanceChart(days: points, dailyGoal: profile.dailyCalorieTarget)
            }
        }
    }

    private func periodReportGrid(profile: UserProfile, report: PeriodWellnessReport) -> some View {
        VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(title: "\(report.timeframe.title) Summary")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: LeanLifeTheme.Spacing.sm) {
                MetricSummaryCard(
                    title: "Avg Daily Intake",
                    value: "\(report.averageDailyIntake) kcal",
                    subtitle: "Target \(profile.dailyCalorieTarget) kcal",
                    systemImage: "fork.knife",
                    accentColor: LeanLifeTheme.Colors.forestGreen
                )
                MetricSummaryCard(
                    title: "Workouts",
                    value: "\(report.workoutCount)",
                    subtitle: "\(report.totalWorkoutMinutes) active min",
                    systemImage: "figure.run",
                    accentColor: LeanLifeTheme.Colors.success
                )
                MetricSummaryCard(
                    title: "Avg Hydration",
                    value: "\(report.averageWaterMl) ml",
                    subtitle: "Goal \(profile.dailyWaterGoalMl) ml",
                    systemImage: "drop.fill",
                    accentColor: LeanLifeTheme.Colors.hydration
                )
                let deltaText: String = {
                    guard let delta = report.weightDeltaKg else { return "—" }
                    let sign = delta > 0 ? "+" : ""
                    if profile.useImperialUnits {
                        return String(format: "%@%.1f lb", sign, delta * 2.20462)
                    }
                    return String(format: "%@%.1f kg", sign, delta)
                }()
                MetricSummaryCard(
                    title: "Period Weight Change",
                    value: deltaText,
                    subtitle: report.weightDeltaKg == nil ? "Log 2+ weigh-ins" : "\(report.timeframe.title) trend",
                    systemImage: "chart.line.uptrend.xyaxis",
                    accentColor: LeanLifeTheme.Colors.forestGreen
                )
            }
        }
    }

    private func weightHistorySection(profile: UserProfile) -> some View {
        let entries = (appState.snapshot?.weightEntries ?? []).sorted { $0.recordedAt > $1.recordedAt }
        return VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.sm) {
            SectionHeaderView(title: "Weight History")
            if entries.isEmpty {
                EmptyStateCard(
                    systemImage: "scalemass.fill",
                    title: "No Weigh-Ins Recorded",
                    message: "Tap + above to record your current weight and start tracking trends."
                )
            } else {
                ForEach(entries.prefix(12)) { entry in
                    LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile.formattedWeight(entry.weightKg))
                                    .font(LeanLifeTheme.Typography.cardTitle())
                                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                                Text(entry.recordedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                            }
                            Spacer()
                            if !entry.note.isEmpty {
                                Text(entry.note)
                                    .font(.caption)
                                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(LeanLifeTheme.Colors.surface, in: Capsule())
                            }
                        }
                    }
                }
            }
        }
    }

    private var logWeightSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.md) {
                if let error = viewModel.errorMessage {
                    StatusBannerView(style: .error, message: error) {
                        viewModel.errorMessage = nil
                    }
                }

                let unit = (appState.profile?.useImperialUnits == true) ? "lb" : "kg"
                LeanLifeTextField(
                    title: "Weight (\(unit))",
                    placeholder: "e.g. 71.8",
                    text: $viewModel.weightInput,
                    systemImage: "scalemass.fill",
                    keyboardType: .decimalPad
                )

                LeanLifeTextField(
                    title: "Note (Optional)",
                    placeholder: "Morning check-in",
                    text: $viewModel.weightNote,
                    systemImage: "note.text"
                )

                PrimaryForestButton(title: "Save Entry", systemImage: "checkmark") {
                    Task {
                        if await viewModel.saveWeight(appState: appState) {
                            viewModel.showLogWeightSheet = false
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
                    Button("Cancel") { viewModel.showLogWeightSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

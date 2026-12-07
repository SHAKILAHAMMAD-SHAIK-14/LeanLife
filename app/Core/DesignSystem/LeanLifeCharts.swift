//
//  LeanLifeCharts.swift
//  LeanLife
//

import Charts
import Foundation
import SwiftUI

/// Weight progression line and area chart built with Swift Charts.
struct WeightTrendChart: View {
    let entries: [WeightChartPoint]
    let targetWeightKg: Double?
    let useImperial: Bool

    var body: some View {
        if entries.isEmpty {
            EmptyStateCard(
                systemImage: "chart.line.uptrend.xyaxis",
                title: "No Weight Logs Yet",
                message: "Log your first weigh-in to visualize your trend over time."
            )
        } else {
            Chart {
                ForEach(entries) { point in
                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Weight", point.displayWeight(useImperial: useImperial))
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                LeanLifeTheme.Colors.forestGreen.opacity(0.28),
                                LeanLifeTheme.Colors.forestGreen.opacity(0.02)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Weight", point.displayWeight(useImperial: useImperial))
                    )
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Date", point.date),
                        y: .value("Weight", point.displayWeight(useImperial: useImperial))
                    )
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .symbolSize(38)
                }

                if let targetWeightKg {
                    let displayTarget = useImperial ? targetWeightKg * 2.20462 : targetWeightKg
                    RuleMark(y: .value("Goal", displayTarget))
                        .foregroundStyle(LeanLifeTheme.Colors.sageGreen)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("Goal \(Int(displayTarget.rounded())) \(useImperial ? "lb" : "kg")")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(LeanLifeTheme.Colors.surface, in: Capsule())
                        }
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) {
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.caption2)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) {
                    AxisGridLine()
                        .foregroundStyle(LeanLifeTheme.Colors.border.opacity(0.6))
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .frame(height: 210)
        }
    }
}

/// Daily calorie intake vs burned bar chart for weekly/monthly reports.
struct CalorieBalanceChart: View {
    let days: [DailyCalorieChartPoint]
    let dailyGoal: Int

    var body: some View {
        if days.allSatisfy({ $0.consumed == 0 && $0.burned == 0 }) {
            EmptyStateCard(
                systemImage: "chart.bar.fill",
                title: "No Calorie Activity Yet",
                message: "Log meals or workouts to see your daily energy balance."
            )
        } else {
            Chart {
                ForEach(days) { day in
                    BarMark(
                        x: .value("Day", day.label),
                        y: .value("Consumed", day.consumed)
                    )
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .cornerRadius(6)
                    .position(by: .value("Type", "Consumed"))

                    BarMark(
                        x: .value("Day", day.label),
                        y: .value("Burned", day.burned)
                    )
                    .foregroundStyle(LeanLifeTheme.Colors.sageGreen)
                    .cornerRadius(6)
                    .position(by: .value("Type", "Burned"))
                }

                RuleMark(y: .value("Target", dailyGoal))
                    .foregroundStyle(LeanLifeTheme.Colors.warning)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            }
            .chartForegroundStyleScale([
                "Consumed": LeanLifeTheme.Colors.forestGreen,
                "Burned": LeanLifeTheme.Colors.sageGreen
            ])
            .chartLegend(position: .bottom, spacing: 16)
            .chartYAxis {
                AxisMarks(position: .leading) {
                    AxisGridLine()
                        .foregroundStyle(LeanLifeTheme.Colors.border.opacity(0.6))
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .frame(height: 210)
        }
    }
}

struct WeightChartPoint: Identifiable, Hashable {
    let id: UUID
    let date: Date
    let weightKg: Double

    func displayWeight(useImperial: Bool) -> Double {
        useImperial ? weightKg * 2.20462 : weightKg
    }
}

struct DailyCalorieChartPoint: Identifiable, Hashable {
    let id: String
    let label: String
    let consumed: Int
    let burned: Int
}

//
//  WeightModels.swift
//  LeanLife
//

import Foundation

struct WeightEntry: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var weightKg: Double
    var note: String
    var recordedAt: Date

    init(id: UUID = UUID(), weightKg: Double, note: String = "", recordedAt: Date = Date()) {
        self.id = id
        self.weightKg = weightKg
        self.note = note
        self.recordedAt = recordedAt
    }
}

enum ProgressTimeframe: String, CaseIterable, Identifiable, Sendable {
    case week = "7D"
    case month = "30D"
    case quarter = "90D"

    var id: String { rawValue }

    var days: Int {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        }
    }

    var title: String {
        switch self {
        case .week: return "Weekly"
        case .month: return "Monthly"
        case .quarter: return "90-Day"
        }
    }
}

struct PeriodWellnessReport: Hashable, Sendable {
    let timeframe: ProgressTimeframe
    let averageDailyIntake: Int
    let averageDailyBurn: Int
    let workoutCount: Int
    let totalWorkoutMinutes: Int
    let averageWaterMl: Int
    let weightDeltaKg: Double?
}

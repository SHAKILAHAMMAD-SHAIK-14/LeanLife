//
//  WorkoutModels.swift
//  LeanLife
//

import Foundation

enum WorkoutCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case cardio
    case strength
    case hiit
    case mobility
    case walking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cardio: return "Cardio"
        case .strength: return "Strength"
        case .hiit: return "HIIT"
        case .mobility: return "Mobility"
        case .walking: return "Walking"
        }
    }

    var icon: String {
        switch self {
        case .cardio: return "heart.circle.fill"
        case .strength: return "dumbbell.fill"
        case .hiit: return "bolt.fill"
        case .mobility: return "figure.yoga"
        case .walking: return "figure.walk"
        }
    }

    var estimatedCaloriesPerMinute: Double {
        switch self {
        case .cardio: return 8.2
        case .strength: return 6.4
        case .hiit: return 10.5
        case .mobility: return 3.6
        case .walking: return 4.8
        }
    }
}

enum DifficultyLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case beginner
    case intermediate
    case advanced

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }
}

struct ExerciseDefinition: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let category: WorkoutCategory
    let difficulty: DifficultyLevel
    let targetMuscles: String
    let defaultDurationMinutes: Int
    let defaultSets: Int
    let defaultReps: String
    let instructions: String
}

struct WorkoutPlan: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let category: WorkoutCategory
    let difficulty: DifficultyLevel
    let estimatedMinutes: Int
    let estimatedCalories: Int
    let exercises: [ExerciseDefinition]
    let recommendedForGoals: [FitnessGoal]
}

struct WorkoutLog: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var title: String
    var category: WorkoutCategory
    var durationMinutes: Int
    var caloriesBurned: Int
    var completedSets: Int
    var notes: String
    var performedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        category: WorkoutCategory,
        durationMinutes: Int,
        caloriesBurned: Int,
        completedSets: Int = 0,
        notes: String = "",
        performedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.durationMinutes = max(1, durationMinutes)
        self.caloriesBurned = max(0, caloriesBurned)
        self.completedSets = max(0, completedSets)
        self.notes = notes
        self.performedAt = performedAt
    }
}

enum WorkoutCatalog {
    static let exercises: [ExerciseDefinition] = [
        ExerciseDefinition(
            id: "brisk_incline_walk",
            name: "Brisk Incline Walk",
            category: .walking,
            difficulty: .beginner,
            targetMuscles: "Cardiovascular, Glutes, Calves",
            defaultDurationMinutes: 30,
            defaultSets: 1,
            defaultReps: "30 min steady pace",
            instructions: "Maintain an upright posture at a brisk pace where conversation feels slightly challenging."
        ),
        ExerciseDefinition(
            id: "goblet_squat",
            name: "Goblet Squat",
            category: .strength,
            difficulty: .beginner,
            targetMuscles: "Quadriceps, Glutes, Core",
            defaultDurationMinutes: 12,
            defaultSets: 3,
            defaultReps: "12 reps",
            instructions: "Hold a dumbbell at chest height, sit hips back with knees tracking toes, and drive smoothly through heels."
        ),
        ExerciseDefinition(
            id: "pushup_incline",
            name: "Incline or Floor Push-Up",
            category: .strength,
            difficulty: .beginner,
            targetMuscles: "Chest, Shoulders, Triceps, Core",
            defaultDurationMinutes: 10,
            defaultSets: 3,
            defaultReps: "10–12 reps",
            instructions: "Keep body in a straight plank line, lower chest with elbows at 45 degrees, and press back up."
        ),
        ExerciseDefinition(
            id: "dumbbell_row",
            name: "Single-Arm Dumbbell Row",
            category: .strength,
            difficulty: .intermediate,
            targetMuscles: "Upper Back, Lats, Biceps",
            defaultDurationMinutes: 12,
            defaultSets: 3,
            defaultReps: "12 reps/side",
            instructions: "Hinge at hips with a flat back and pull dumbbell toward your hip pocket without twisting."
        ),
        ExerciseDefinition(
            id: "hiit_intervals",
            name: "Low-Impact Metabolic Circuit",
            category: .hiit,
            difficulty: .intermediate,
            targetMuscles: "Full Body Conditioning",
            defaultDurationMinutes: 20,
            defaultSets: 4,
            defaultReps: "40s work / 20s rest",
            instructions: "Alternate bodyweight squats, step-back lunges, mountain climbers, and shadow boxing."
        ),
        ExerciseDefinition(
            id: "zone2_cycling",
            name: "Zone 2 Endurance Ride",
            category: .cardio,
            difficulty: .beginner,
            targetMuscles: "Heart, Quads, Hamstrings",
            defaultDurationMinutes: 35,
            defaultSets: 1,
            defaultReps: "35 min steady",
            instructions: "Ride at 65–70% max heart rate to maximize aerobic fat oxidation and recovery."
        ),
        ExerciseDefinition(
            id: "mobility_flow",
            name: "Evening Mobility & Core Reset",
            category: .mobility,
            difficulty: .beginner,
            targetMuscles: "Hips, Thoracic Spine, Deep Core",
            defaultDurationMinutes: 15,
            defaultSets: 2,
            defaultReps: "45s holds",
            instructions: "Move smoothly through cat-cow, world's greatest stretch, glute bridges, and dead bugs."
        ),
        ExerciseDefinition(
            id: "rdl_dumbbells",
            name: "Dumbbell Romanian Deadlift",
            category: .strength,
            difficulty: .intermediate,
            targetMuscles: "Hamstrings, Glutes, Lower Back",
            defaultDurationMinutes: 14,
            defaultSets: 3,
            defaultReps: "10–12 reps",
            instructions: "Soften knees, hinge hips backward keeping weights close to thighs, and squeeze glutes at top."
        )
    ]

    static let plans: [WorkoutPlan] = [
        WorkoutPlan(
            id: "plan_fat_burn_foundation",
            title: "Forest Trail Fat-Burn Foundation",
            subtitle: "Joint-friendly cardio + full-body strength",
            category: .walking,
            difficulty: .beginner,
            estimatedMinutes: 35,
            estimatedCalories: 230,
            exercises: [exercises[0], exercises[1], exercises[6]],
            recommendedForGoals: [.loseWeight, .steadyFatLoss]
        ),
        WorkoutPlan(
            id: "plan_lean_strength",
            title: "Lean Strength Sculpt",
            subtitle: "Compound dumbbell movements for metabolic boost",
            category: .strength,
            difficulty: .intermediate,
            estimatedMinutes: 36,
            estimatedCalories: 245,
            exercises: [exercises[1], exercises[2], exercises[3], exercises[7]],
            recommendedForGoals: [.buildLeanMuscle, .steadyFatLoss]
        ),
        WorkoutPlan(
            id: "plan_metabolic_express",
            title: "20-Minute Metabolic Express",
            subtitle: "High-efficiency calorie burn for busy days",
            category: .hiit,
            difficulty: .intermediate,
            estimatedMinutes: 20,
            estimatedCalories: 210,
            exercises: [exercises[4], exercises[6]],
            recommendedForGoals: [.loseWeight, .maintainWellness]
        ),
        WorkoutPlan(
            id: "plan_active_recovery",
            title: "Zone 2 & Mobility Restore",
            subtitle: "Lower cortisol and sustain weekly consistency",
            category: .mobility,
            difficulty: .beginner,
            estimatedMinutes: 30,
            estimatedCalories: 165,
            exercises: [exercises[5], exercises[6]],
            recommendedForGoals: [.maintainWellness, .loseWeight, .steadyFatLoss]
        )
    ]
}

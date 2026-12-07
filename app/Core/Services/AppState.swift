//
//  AppState.swift
//  LeanLife
//

import Foundation
import Observation
import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case dashboard
    case nutrition
    case workouts
    case progress
    case coach

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Today"
        case .nutrition: return "Nutrition"
        case .workouts: return "Workouts"
        case .progress: return "Progress"
        case .coach: return "Coach"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "leaf.fill"
        case .nutrition: return "fork.knife"
        case .workouts: return "figure.run"
        case .progress: return "chart.xyaxis.line"
        case .coach: return "sparkles"
        }
    }
}

struct ToastNotice: Equatable {
    let id = UUID()
    let message: String
    let systemImage: String
}

/// Root observable application state coordinating session, wellness data, and global feedback.
@MainActor
@Observable
final class AppState {
    enum SessionPhase: Equatable {
        case loading
        case unauthenticated
        case onboarding
        case authenticated
    }

    var sessionPhase: SessionPhase = .loading
    var selectedTab: MainTab = .dashboard
    var currentUser: AuthenticatedUser?
    var snapshot: UserWellnessSnapshot?
    var toast: ToastNotice?
    var globalError: String?
    var isSyncing: Bool = false

    private let authService = AuthService.shared
    private let dataService = WellnessDataService.shared
    private let notificationService = NotificationService.shared

    var profile: UserProfile? { snapshot?.profile }

    // MARK: - Lifecycle & Auth

    func bootstrap() async {
        FirebaseManager.shared.configureIfAvailable()
        if let existingUser = authService.currentSession() {
            await establishSession(for: existingUser)
        } else {
            sessionPhase = .unauthenticated
        }
    }

    func establishSession(for user: AuthenticatedUser) async {
        currentUser = user
        isSyncing = true
        defer { isSyncing = false }

        do {
            let loaded = try await dataService.loadSnapshot(for: user)
            snapshot = loaded
            sessionPhase = loaded.profile.hasCompletedOnboarding ? .authenticated : .onboarding
        } catch {
            globalError = error.localizedDescription
            sessionPhase = .unauthenticated
        }
    }

    func completeOnboarding(with updatedProfile: UserProfile) async throws {
        var finalProfile = updatedProfile
        finalProfile.hasCompletedOnboarding = true
        finalProfile.startingWeightKg = finalProfile.currentWeightKg
        finalProfile.updatedAt = Date()

        var currentSnapshot = snapshot ?? UserWellnessSnapshot(
            profile: finalProfile,
            foodEntries: [],
            waterLogs: [],
            workoutLogs: [],
            weightEntries: [],
            coachMessages: []
        )
        currentSnapshot.profile = finalProfile
        if currentSnapshot.weightEntries.isEmpty {
            currentSnapshot.weightEntries.append(
                WeightEntry(weightKg: finalProfile.currentWeightKg, note: "Starting weight")
            )
        }
        try await persist(currentSnapshot)
        sessionPhase = .authenticated
        showToast("Your personalized LeanLife plan is ready", icon: "checkmark.circle.fill")
    }

    func signOut() {
        do {
            try authService.signOut()
            currentUser = nil
            snapshot = nil
            selectedTab = .dashboard
            sessionPhase = .unauthenticated
        } catch {
            globalError = error.localizedDescription
        }
    }

    func deleteAccount() async throws {
        guard let uid = currentUser?.uid else { return }
        try await authService.deleteAccount(uid: uid)
        currentUser = nil
        snapshot = nil
        selectedTab = .dashboard
        sessionPhase = .unauthenticated
    }

    // MARK: - Wellness Mutations

    func addFoodEntry(_ entry: FoodEntry) async throws {
        try dataService.validateFoodEntry(entry)
        guard var current = snapshot else { return }
        current.foodEntries.insert(entry, at: 0)
        try await persist(current)
        showToast("Logged \(entry.name)", icon: "fork.knife.circle.fill")
    }

    func deleteFoodEntry(id: UUID) async {
        guard var current = snapshot else { return }
        current.foodEntries.removeAll { $0.id == id }
        do {
            try await persist(current)
        } catch {
            globalError = error.localizedDescription
        }
    }

    func addWater(amountMl: Int) async {
        guard var current = snapshot else { return }
        let todayTotal = waterIntake(on: Date())
        if amountMl < 0 && todayTotal <= 0 { return }
        let clamped = amountMl < 0 ? -min(abs(amountMl), todayTotal) : amountMl
        current.waterLogs.append(WaterLogEntry(amountMl: clamped))
        do {
            try await persist(current)
            if clamped > 0 {
                showToast("+\(clamped) ml water logged", icon: "drop.fill")
            }
        } catch {
            globalError = error.localizedDescription
        }
    }

    func logWorkout(_ log: WorkoutLog) async {
        guard var current = snapshot else { return }
        current.workoutLogs.insert(log, at: 0)
        do {
            try await persist(current)
            showToast("Completed \(log.title)", icon: "flame.fill")
        } catch {
            globalError = error.localizedDescription
        }
    }

    func deleteWorkout(id: UUID) async {
        guard var current = snapshot else { return }
        current.workoutLogs.removeAll { $0.id == id }
        do {
            try await persist(current)
        } catch {
            globalError = error.localizedDescription
        }
    }

    func logWeight(weightKg: Double, note: String) async throws {
        try dataService.validateWeight(weightKg)
        guard var current = snapshot else { return }
        let entry = WeightEntry(weightKg: weightKg, note: note.trimmingCharacters(in: .whitespacesAndNewlines))
        current.weightEntries.append(entry)
        current.weightEntries.sort { $0.recordedAt < $1.recordedAt }
        current.profile.currentWeightKg = weightKg
        current.profile.updatedAt = Date()
        try await persist(current)
        showToast("Weight updated", icon: "scalemass.fill")
    }

    func updateProfile(_ updated: UserProfile) async throws {
        guard var current = snapshot else { return }
        var copy = updated
        copy.updatedAt = Date()
        current.profile = copy
        try await persist(current)
        await notificationService.syncReminders(with: copy.notificationPreferences)
        showToast("Profile updated", icon: "checkmark.circle.fill")
    }

    func appendCoachMessages(_ messages: [CoachMessage]) async {
        guard var current = snapshot else { return }
        current.coachMessages.append(contentsOf: messages)
        do {
            try await persist(current)
        } catch {
            globalError = error.localizedDescription
        }
    }

    func clearCoachHistory() async {
        guard var current = snapshot else { return }
        current.coachMessages.removeAll()
        do {
            try await persist(current)
            showToast("Coach conversation cleared", icon: "trash")
        } catch {
            globalError = error.localizedDescription
        }
    }

    // MARK: - Computed Day & Period Queries

    func nutritionSummary(on date: Date) -> DailyNutritionSummary {
        let calendar = Calendar.current
        let entries = (snapshot?.foodEntries ?? []).filter {
            calendar.isDate($0.loggedAt, inSameDayAs: date)
        }
        return DailyNutritionSummary(date: date, entries: entries)
    }

    func workouts(on date: Date) -> [WorkoutLog] {
        let calendar = Calendar.current
        return (snapshot?.workoutLogs ?? []).filter {
            calendar.isDate($0.performedAt, inSameDayAs: date)
        }
    }

    func caloriesBurned(on date: Date) -> Int {
        workouts(on: date).reduce(0) { $0 + $1.caloriesBurned }
    }

    func waterIntake(on date: Date) -> Int {
        let calendar = Calendar.current
        return max(0, (snapshot?.waterLogs ?? []).filter {
            calendar.isDate($0.loggedAt, inSameDayAs: date)
        }.reduce(0) { $0 + $1.amountMl })
    }

    func exportUserDataJSON() -> String {
        guard let snapshot else { return "{}" }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(snapshot),
              let text = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return text
    }

    // MARK: - Private

    private func persist(_ updated: UserWellnessSnapshot) async throws {
        try await dataService.saveSnapshot(updated)
        snapshot = updated
    }

    func showToast(_ message: String, icon: String) {
        let notice = ToastNotice(message: message, systemImage: icon)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            toast = notice
        }
        Task {
            try? await Task.sleep(for: .seconds(2.4))
            if toast?.id == notice.id {
                withAnimation(.easeOut(duration: 0.25)) {
                    toast = nil
                }
            }
        }
    }
}

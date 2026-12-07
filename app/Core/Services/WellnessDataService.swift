//
//  WellnessDataService.swift
//  LeanLife
//

import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

#if canImport(FirebaseStorage)
import FirebaseStorage
#endif

enum WellnessValidationError: LocalizedError {
    case invalidProfileMetrics(String)
    case invalidFoodEntry(String)
    case invalidWeight(String)

    var errorDescription: String? {
        switch self {
        case .invalidProfileMetrics(let msg),
             .invalidFoodEntry(let msg),
             .invalidWeight(let msg):
            return msg
        }
    }
}

/// Manages user wellness state, input validation, local persistence, and Cloud Firestore synchronization.
@MainActor
final class WellnessDataService {
    static let shared = WellnessDataService()

    private let persistence = PersistenceService.shared
    private let firebase = FirebaseManager.shared

    private init() {}

    func loadSnapshot(for user: AuthenticatedUser) async throws -> UserWellnessSnapshot {
        if let local = try persistence.loadSnapshot(for: user.uid) {
            return local
        }

        #if canImport(FirebaseFirestore)
        if firebase.isCloudReady, let remoteProfile = try await fetchRemoteProfile(uid: user.uid) {
            let snapshot = UserWellnessSnapshot(
                profile: remoteProfile,
                foodEntries: [],
                waterLogs: [],
                workoutLogs: [],
                weightEntries: [],
                coachMessages: []
            )
            try persistence.saveSnapshot(snapshot)
            return snapshot
        }
        #endif

        let fresh = UserWellnessSnapshot(
            profile: .empty(uid: user.uid, email: user.email, fullName: user.displayName),
            foodEntries: [],
            waterLogs: [],
            workoutLogs: [],
            weightEntries: [],
            coachMessages: []
        )
        try persistence.saveSnapshot(fresh)
        return fresh
    }

    func saveSnapshot(_ snapshot: UserWellnessSnapshot) async throws {
        try validateProfile(snapshot.profile)
        try persistence.saveSnapshot(snapshot)
        await syncProfileToCloudIfReady(snapshot.profile)
    }

    func validateProfile(_ profile: UserProfile) throws {
        guard UserProfile.validAgeRange.contains(profile.age) else {
            throw WellnessValidationError.invalidProfileMetrics("Age must be between \(UserProfile.validAgeRange.lowerBound) and \(UserProfile.validAgeRange.upperBound) years.")
        }
        guard UserProfile.validHeightCmRange.contains(profile.heightCm) else {
            throw WellnessValidationError.invalidProfileMetrics("Height must be between \(Int(UserProfile.validHeightCmRange.lowerBound)) cm and \(Int(UserProfile.validHeightCmRange.upperBound)) cm.")
        }
        guard UserProfile.validWeightKgRange.contains(profile.currentWeightKg),
              UserProfile.validWeightKgRange.contains(profile.targetWeightKg) else {
            throw WellnessValidationError.invalidProfileMetrics("Weight must be between \(Int(UserProfile.validWeightKgRange.lowerBound)) kg and \(Int(UserProfile.validWeightKgRange.upperBound)) kg.")
        }
    }

    func validateFoodEntry(_ entry: FoodEntry) throws {
        let trimmed = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw WellnessValidationError.invalidFoodEntry("Please enter a food or meal name.")
        }
        guard (1...5000).contains(entry.calories) else {
            throw WellnessValidationError.invalidFoodEntry("Calories must be between 1 and 5,000 kcal.")
        }
    }

    func validateWeight(_ weightKg: Double) throws {
        guard (25...350).contains(weightKg) else {
            throw WellnessValidationError.invalidWeight("Please enter a realistic weight between 25 kg and 350 kg.")
        }
    }

    func uploadAvatarIfCloudReady(uid: String, data: Data) async {
        #if canImport(FirebaseStorage)
        guard firebase.isCloudReady else { return }
        let ref = Storage.storage().reference().child("users/\(uid)/avatar.jpg")
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        _ = try? await ref.putDataAsync(data, metadata: metadata)
        #endif
    }

    private func syncProfileToCloudIfReady(_ profile: UserProfile) async {
        #if canImport(FirebaseFirestore)
        guard firebase.isCloudReady else { return }
        let db = Firestore.firestore()
        let payload: [String: Any] = [
            "fullName": profile.fullName,
            "email": profile.email,
            "age": profile.age,
            "sex": profile.sex.rawValue,
            "heightCm": profile.heightCm,
            "startingWeightKg": profile.startingWeightKg,
            "currentWeightKg": profile.currentWeightKg,
            "targetWeightKg": profile.targetWeightKg,
            "goal": profile.goal.rawValue,
            "activityLevel": profile.activityLevel.rawValue,
            "dietaryPreference": profile.dietaryPreference.rawValue,
            "useImperialUnits": profile.useImperialUnits,
            "dailyWaterGoalMl": profile.dailyWaterGoalMl,
            "hasCompletedOnboarding": profile.hasCompletedOnboarding,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        try? await db.collection("users").document(profile.id).setData(payload, merge: true)
        #endif
    }

    #if canImport(FirebaseFirestore)
    private func fetchRemoteProfile(uid: String) async throws -> UserProfile? {
        let doc = try await Firestore.firestore().collection("users").document(uid).getDocument()
        guard let data = doc.data() else { return nil }
        var profile = UserProfile.empty(
            uid: uid,
            email: data["email"] as? String ?? "",
            fullName: data["fullName"] as? String ?? "LeanLife Member"
        )
        profile.age = data["age"] as? Int ?? profile.age
        if let sexRaw = data["sex"] as? String, let sex = BiologicalSex(rawValue: sexRaw) {
            profile.sex = sex
        }
        profile.heightCm = data["heightCm"] as? Double ?? profile.heightCm
        profile.startingWeightKg = data["startingWeightKg"] as? Double ?? profile.startingWeightKg
        profile.currentWeightKg = data["currentWeightKg"] as? Double ?? profile.currentWeightKg
        profile.targetWeightKg = data["targetWeightKg"] as? Double ?? profile.targetWeightKg
        if let goalRaw = data["goal"] as? String, let goal = FitnessGoal(rawValue: goalRaw) {
            profile.goal = goal
        }
        if let activityRaw = data["activityLevel"] as? String, let activity = ActivityLevel(rawValue: activityRaw) {
            profile.activityLevel = activity
        }
        if let dietRaw = data["dietaryPreference"] as? String, let diet = DietaryPreference(rawValue: dietRaw) {
            profile.dietaryPreference = diet
        }
        profile.useImperialUnits = data["useImperialUnits"] as? Bool ?? profile.useImperialUnits
        profile.dailyWaterGoalMl = data["dailyWaterGoalMl"] as? Int ?? profile.dailyWaterGoalMl
        profile.hasCompletedOnboarding = data["hasCompletedOnboarding"] as? Bool ?? profile.hasCompletedOnboarding
        return profile
    }
    #endif
}

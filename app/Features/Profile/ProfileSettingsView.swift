//
//  ProfileSettingsView.swift
//  LeanLife
//

import PhotosUI
import SwiftUI

struct ProfileSettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ProfileViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            List {
                if let error = viewModel.errorMessage {
                    Section {
                        StatusBannerView(style: .error, message: error) {
                            viewModel.errorMessage = nil
                        }
                    }
                }

                if let profile = appState.profile {
                    profileHeaderSection(profile: profile)
                    wellnessPlanSection(profile: profile)
                    notificationsSection(profile: profile)
                    privacySection(profile: profile)
                    backendSection
                    accountSection
                }
            }
            .navigationTitle("Profile & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onChange(of: selectedPhotoItem) { _, newValue in
                Task { await viewModel.updateAvatar(from: newValue, appState: appState) }
            }
            .sheet(isPresented: $viewModel.showEditProfile) {
                if let profile = appState.profile {
                    EditProfileSheet(profile: profile)
                }
            }
            .sheet(isPresented: $viewModel.showEditGoals) {
                if let profile = appState.profile {
                    EditGoalsSheet(profile: profile)
                }
            }
            .sheet(isPresented: $viewModel.showBackendStatus) {
                BackendStatusView()
            }
            .sheet(isPresented: $viewModel.showExportSheet) {
                ExportDataSheet(jsonText: viewModel.exportedJSON)
            }
            .confirmationDialog("Sign Out of LeanLife?", isPresented: $viewModel.showSignOutConfirmation) {
                Button("Sign Out", role: .destructive) {
                    dismiss()
                    appState.signOut()
                }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Delete Account & Data?", isPresented: $viewModel.showDeleteConfirmation) {
                Button("Delete Permanently", role: .destructive) {
                    Task {
                        try? await appState.deleteAccount()
                        dismiss()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently deletes your local wellness history and disconnects your account.")
            }
        }
    }

    private func profileHeaderSection(profile: UserProfile) -> some View {
        Section {
            HStack(spacing: LeanLifeTheme.Spacing.md) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    ZStack(alignment: .bottomTrailing) {
                        if let data = profile.avatarData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 62))
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                        }

                        Image(systemName: "camera.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white, LeanLifeTheme.Colors.forestGreen)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.fullName)
                        .font(LeanLifeTheme.Typography.cardTitle())
                    Text(profile.email.isEmpty ? "Private Account" : profile.email)
                        .font(.caption)
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    Text("\(profile.age) yrs • \(profile.formattedHeight()) • \(profile.formattedWeight(profile.currentWeightKg))")
                        .font(.caption)
                        .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                }
            }
            .padding(.vertical, 4)

            Button {
                viewModel.showEditProfile = true
            } label: {
                Label("Edit Personal Information", systemImage: "person.text.rectangle")
            }
        }
    }

    private func wellnessPlanSection(profile: UserProfile) -> some View {
        Section("Fitness & Nutrition Goals") {
            LabeledContent("Primary Goal", value: profile.goal.title)
            LabeledContent("Target Weight", value: profile.formattedWeight(profile.targetWeightKg))
            LabeledContent("Daily Calorie Budget", value: "\(profile.dailyCalorieTarget) kcal")
            LabeledContent("Dietary Style", value: profile.dietaryPreference.title)

            Button {
                viewModel.showEditGoals = true
            } label: {
                Label("Adjust Goals & Units", systemImage: "slider.horizontal.3")
            }
        }
    }

    private func notificationsSection(profile: UserProfile) -> some View {
        Section("Notification Preferences") {
            Toggle("Meal Logging Reminders", isOn: Binding(
                get: { profile.notificationPreferences.mealRemindersEnabled },
                set: { newValue in
                    var updated = profile
                    updated.notificationPreferences.mealRemindersEnabled = newValue
                    Task { await viewModel.updateNotifications(for: updated, appState: appState) }
                }
            ))
            Toggle("Hydration Reminders", isOn: Binding(
                get: { profile.notificationPreferences.hydrationRemindersEnabled },
                set: { newValue in
                    var updated = profile
                    updated.notificationPreferences.hydrationRemindersEnabled = newValue
                    Task { await viewModel.updateNotifications(for: updated, appState: appState) }
                }
            ))
            Toggle("Daily Workout Reminders", isOn: Binding(
                get: { profile.notificationPreferences.workoutRemindersEnabled },
                set: { newValue in
                    var updated = profile
                    updated.notificationPreferences.workoutRemindersEnabled = newValue
                    Task { await viewModel.updateNotifications(for: updated, appState: appState) }
                }
            ))
        }
    }

    private func privacySection(profile: UserProfile) -> some View {
        Section("Privacy & Data") {
            Toggle("Share Daily Log Context with AI Coach", isOn: Binding(
                get: { profile.privacySettings.shareContextWithAICoach },
                set: { newValue in
                    var updated = profile
                    updated.privacySettings.shareContextWithAICoach = newValue
                    Task { try? await appState.updateProfile(updated) }
                }
            ))
            Toggle("Hide Weight Tile on Dashboard", isOn: Binding(
                get: { profile.privacySettings.hideWeightOnDashboard },
                set: { newValue in
                    var updated = profile
                    updated.privacySettings.hideWeightOnDashboard = newValue
                    Task { try? await appState.updateProfile(updated) }
                }
            ))
            Button {
                viewModel.exportedJSON = appState.exportUserDataJSON()
                viewModel.showExportSheet = true
            } label: {
                Label("Export My Wellness Data (JSON)", systemImage: "square.and.arrow.up")
            }
        }
    }

    private var backendSection: some View {
        Section("Cloud & Firebase Integration") {
            Button {
                viewModel.showBackendStatus = true
            } label: {
                HStack {
                    Label("Firebase & AI Backend Status", systemImage: "server.rack")
                    Spacer()
                    Text(FirebaseManager.shared.isCloudReady ? "Connected" : "Local Mode")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(FirebaseManager.shared.isCloudReady ? LeanLifeTheme.Colors.success : LeanLifeTheme.Colors.warning)
                }
            }
        }
    }

    private var accountSection: some View {
        Section("Account Management") {
            Button {
                viewModel.showSignOutConfirmation = true
            } label: {
                Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
            }

            Button(role: .destructive) {
                viewModel.showDeleteConfirmation = true
            } label: {
                Label("Delete Account", systemImage: "trash.fill")
            }
        }
    }
}

private struct EditProfileSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State var draft: UserProfile
    @State private var errorMessage: String?

    init(profile: UserProfile) {
        _draft = State(initialValue: profile)
    }

    var body: some View {
        NavigationStack {
            Form {
                if let errorMessage {
                    StatusBannerView(style: .error, message: errorMessage)
                }
                Section("Identity") {
                    TextField("Full Name", text: $draft.fullName)
                    Stepper("Age: \(draft.age)", value: $draft.age, in: 13...110)
                    Picker("Biological Reference", selection: $draft.sex) {
                        ForEach(BiologicalSex.allCases) { sex in
                            Text(sex.title).tag(sex)
                        }
                    }
                }
                Section("Measurements") {
                    Toggle("Use Imperial Units (lb / ft)", isOn: $draft.useImperialUnits)
                    HStack {
                        Text("Height")
                        Spacer()
                        Text(draft.formattedHeight())
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Slider(value: $draft.heightCm, in: 120...220, step: 1)
                }
            }
            .navigationTitle("Personal Information")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            do {
                                try await appState.updateProfile(draft)
                                dismiss()
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct EditGoalsSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State var draft: UserProfile
    @State private var errorMessage: String?
    @State private var showCalorieBreakdown = false

    init(profile: UserProfile) {
        _draft = State(initialValue: profile)
    }

    var body: some View {
        NavigationStack {
            Form {
                if let errorMessage {
                    StatusBannerView(style: .error, message: errorMessage)
                }
                Section("Targets") {
                    Picker("Goal", selection: $draft.goal) {
                        ForEach(FitnessGoal.allCases) { goal in
                            Text(goal.title).tag(goal)
                        }
                    }
                    Picker("Activity Level", selection: $draft.activityLevel) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                    Picker("Dietary Preference", selection: $draft.dietaryPreference) {
                        ForEach(DietaryPreference.allCases) { pref in
                            Text(pref.title).tag(pref)
                        }
                    }
                    HStack {
                        Text("Target Weight")
                        Spacer()
                        Text(draft.formattedWeight(draft.targetWeightKg))
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    Slider(value: $draft.targetWeightKg, in: 35...180, step: 0.5)

                    Stepper("Water Goal: \(draft.dailyWaterGoalMl) ml", value: $draft.dailyWaterGoalMl, in: 1250...5000, step: 250)
                }

                Section("Recalculated Daily Plan") {
                    LabeledContent("Estimated TDEE", value: "\(Int(draft.estimatedTDEE.rounded())) kcal")
                    LabeledContent("Goal Adjustment", value: draft.goal.adjustmentDisplayText)
                    LabeledContent("Daily Food Budget", value: "\(draft.dailyCalorieTarget) kcal")
                    LabeledContent("Protein", value: "\(Int(draft.macroTargets.proteinGrams)) g")
                    LabeledContent("Carbs", value: "\(Int(draft.macroTargets.carbsGrams)) g")
                    LabeledContent("Fat", value: "\(Int(draft.macroTargets.fatGrams)) g")

                    Button {
                        showCalorieBreakdown = true
                    } label: {
                        Label("How Target Is Calculated", systemImage: "info.circle")
                    }
                }
            }
            .sheet(isPresented: $showCalorieBreakdown) {
                CalorieTargetBreakdownSheet(profile: draft)
            }
            .navigationTitle("Fitness Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            do {
                                try await appState.updateProfile(draft)
                                dismiss()
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct BackendStatusView: View {
    @Environment(\.dismiss) private var dismiss
    private let firebase = FirebaseManager.shared

    var body: some View {
        NavigationStack {
            List {
                Section("Current Status") {
                    statusRow("GoogleService-Info.plist", ready: firebase.hasGoogleServicePlist)
                    statusRow("FirebaseCore SDK", ready: firebase.hasFirebaseSDKLinked)
                    statusRow("FirebaseAuth SDK", ready: firebase.hasFirebaseAuthLinked)
                    statusRow("FirebaseFirestore SDK", ready: firebase.hasFirestoreLinked)
                    statusRow("FirebaseFunctions SDK", ready: firebase.hasFunctionsLinked)
                    statusRow("FirebaseMessaging SDK", ready: firebase.hasMessagingLinked)
                }

                Section("Setup Summary") {
                    Text(firebase.configurationMessage)
                        .font(.subheadline)
                    Text("See backend/firebase/FIREBASE_SETUP.md in the project directory for step-by-step Xcode SPM, GoogleService-Info.plist, Firestore rules, and Cloud Functions deployment instructions.")
                        .font(.caption)
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
            }
            .navigationTitle("Backend Setup Status")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func statusRow(_ title: String, ready: Bool) -> some View {
        HStack {
            Text(title)
            Spacer()
            Label(ready ? "Ready" : "Pending", systemImage: ready ? "checkmark.circle.fill" : "clock.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(ready ? LeanLifeTheme.Colors.success : LeanLifeTheme.Colors.warning)
        }
    }
}

private struct ExportDataSheet: View {
    @Environment(\.dismiss) private var dismiss
    let jsonText: String

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(jsonText)
                    .font(.system(.caption, design: .monospaced))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("Wellness Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: jsonText) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

//
//  ProfileViewModel.swift
//  LeanLife
//

import Foundation
import Observation
import PhotosUI
import SwiftUI

@MainActor
@Observable
final class ProfileViewModel {
    var showEditProfile = false
    var showEditGoals = false
    var showBackendStatus = false
    var showExportSheet = false
    var showDeleteConfirmation = false
    var showSignOutConfirmation = false
    var errorMessage: String?
    var exportedJSON: String = ""

    func updateAvatar(from item: PhotosPickerItem?, appState: AppState) async {
        guard let item, var profile = appState.profile else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data),
               let compressed = uiImage.jpegData(compressionQuality: 0.72) {
                profile.avatarData = compressed
                try await appState.updateProfile(profile)
                await WellnessDataService.shared.uploadAvatarIfCloudReady(uid: profile.id, data: compressed)
            }
        } catch {
            errorMessage = "Could not update profile photo."
        }
    }

    func updateNotifications(for profile: UserProfile, appState: AppState) async {
        let granted = await NotificationService.shared.requestAuthorization()
        if !granted {
            errorMessage = "Enable notifications in iOS Settings to receive daily reminders."
        }
        do {
            try await appState.updateProfile(profile)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

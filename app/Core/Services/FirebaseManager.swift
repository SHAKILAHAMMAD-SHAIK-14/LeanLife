//
//  FirebaseManager.swift
//  LeanLife
//

import Foundation

#if canImport(FirebaseCore)
import FirebaseCore
#endif

/// Centralizes Firebase SDK availability detection and safe initialization.
/// Prevents startup crashes when `GoogleService-Info.plist` has not yet been added to the Xcode target.
@MainActor
final class FirebaseManager {
    static let shared = FirebaseManager()

    private(set) var isConfigured: Bool = false
    private(set) var configurationMessage: String = "Checking Firebase configuration..."

    var hasGoogleServicePlist: Bool {
        Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil
    }

    var hasFirebaseSDKLinked: Bool {
        #if canImport(FirebaseCore)
        return true
        #else
        return false
        #endif
    }

    var hasFirebaseAuthLinked: Bool {
        #if canImport(FirebaseAuth)
        return true
        #else
        return false
        #endif
    }

    var hasFirestoreLinked: Bool {
        #if canImport(FirebaseFirestore)
        return true
        #else
        return false
        #endif
    }

    var hasFunctionsLinked: Bool {
        #if canImport(FirebaseFunctions)
        return true
        #else
        return false
        #endif
    }

    var hasMessagingLinked: Bool {
        #if canImport(FirebaseMessaging)
        return true
        #else
        return false
        #endif
    }

    var isCloudReady: Bool {
        isConfigured && hasGoogleServicePlist && hasFirebaseSDKLinked
    }

    private init() {}

    func configureIfAvailable() {
        guard hasGoogleServicePlist else {
            isConfigured = false
            configurationMessage = "GoogleService-Info.plist is not bundled yet. Running in secure on-device persistence mode."
            return
        }

        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        isConfigured = true
        configurationMessage = "Firebase connected."
        #else
        isConfigured = false
        configurationMessage = "GoogleService-Info.plist found, but firebase-ios-sdk Swift Package is not linked in Xcode yet."
        #endif
    }
}

//
//  AuthService.swift
//  LeanLife
//

import AuthenticationServices
import CryptoKit
import Foundation
import Security
import UIKit

#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

struct AuthenticatedUser: Equatable, Sendable {
    let uid: String
    let email: String
    let displayName: String
    let provider: String
}

enum AuthServiceError: LocalizedError {
    case invalidEmail
    case weakPassword
    case emptyName
    case invalidCredentials
    case accountAlreadyExists
    case appleSignInCanceled
    case googleNotConfigured
    case firebaseError(String)

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Please enter a valid email address."
        case .weakPassword:
            return "Password must be at least 8 characters and include a letter and a number."
        case .emptyName:
            return "Please enter your full name."
        case .invalidCredentials:
            return "Incorrect email or password. Please check your details and try again."
        case .accountAlreadyExists:
            return "An account with this email already exists."
        case .appleSignInCanceled:
            return "Apple Sign-In was canceled."
        case .googleNotConfigured:
            return "Google Sign-In requires GoogleService-Info.plist and the GoogleSignIn SDK linked in Xcode. See Backend Setup in Profile."
        case .firebaseError(let message):
            return message
        }
    }
}

@MainActor
final class AuthService {
    static let shared = AuthService()

    private let persistence = PersistenceService.shared
    private let firebase = FirebaseManager.shared

    private init() {}

    func currentSession() -> AuthenticatedUser? {
        #if canImport(FirebaseAuth)
        if firebase.isCloudReady, let user = Auth.auth().currentUser {
            return AuthenticatedUser(
                uid: user.uid,
                email: user.email ?? "",
                displayName: user.displayName ?? "LeanLife Member",
                provider: "firebase"
            )
        }
        #endif

        guard let uid = persistence.loadActiveSessionUID() else { return nil }
        let accounts = persistence.loadLocalAccounts()
        if let account = accounts.first(where: { $0.uid == uid }) {
            return AuthenticatedUser(
                uid: account.uid,
                email: account.email,
                displayName: account.fullName,
                provider: account.provider
            )
        }
        return nil
    }

    func signIn(email: String, password: String) async throws -> AuthenticatedUser {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard Self.isValidEmail(normalizedEmail) else {
            throw AuthServiceError.invalidEmail
        }
        guard !password.isEmpty else {
            throw AuthServiceError.invalidCredentials
        }

        #if canImport(FirebaseAuth)
        if firebase.isCloudReady {
            do {
                let result = try await Auth.auth().signIn(withEmail: normalizedEmail, password: password)
                let user = result.user
                return AuthenticatedUser(
                    uid: user.uid,
                    email: user.email ?? normalizedEmail,
                    displayName: user.displayName ?? "LeanLife Member",
                    provider: "firebase"
                )
            } catch {
                throw AuthServiceError.firebaseError(error.localizedDescription)
            }
        }
        #endif

        let accounts = persistence.loadLocalAccounts()
        guard let account = accounts.first(where: { $0.email == normalizedEmail }) else {
            throw AuthServiceError.invalidCredentials
        }
        let candidateHash = PersistenceService.hashPassword(password, saltHex: account.saltHex)
        guard candidateHash == account.passwordHashHex else {
            throw AuthServiceError.invalidCredentials
        }
        persistence.saveActiveSessionUID(account.uid)
        return AuthenticatedUser(
            uid: account.uid,
            email: account.email,
            displayName: account.fullName,
            provider: account.provider
        )
    }

    func signUp(fullName: String, email: String, password: String) async throws -> AuthenticatedUser {
        let trimmedName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard trimmedName.count >= 2 else { throw AuthServiceError.emptyName }
        guard Self.isValidEmail(normalizedEmail) else { throw AuthServiceError.invalidEmail }
        guard Self.isStrongPassword(password) else { throw AuthServiceError.weakPassword }

        #if canImport(FirebaseAuth)
        if firebase.isCloudReady {
            do {
                let result = try await Auth.auth().createUser(withEmail: normalizedEmail, password: password)
                let changeRequest = result.user.createProfileChangeRequest()
                changeRequest.displayName = trimmedName
                try await changeRequest.commitChanges()
                return AuthenticatedUser(
                    uid: result.user.uid,
                    email: normalizedEmail,
                    displayName: trimmedName,
                    provider: "firebase"
                )
            } catch {
                throw AuthServiceError.firebaseError(error.localizedDescription)
            }
        }
        #endif

        var accounts = persistence.loadLocalAccounts()
        if accounts.contains(where: { $0.email == normalizedEmail }) {
            throw AuthServiceError.accountAlreadyExists
        }

        let salt = PersistenceService.generateSaltHex()
        let hash = PersistenceService.hashPassword(password, saltHex: salt)
        let account = StoredLocalAccount(
            uid: UUID().uuidString,
            email: normalizedEmail,
            fullName: trimmedName,
            saltHex: salt,
            passwordHashHex: hash,
            provider: "local"
        )
        accounts.append(account)
        try persistence.saveLocalAccounts(accounts)
        persistence.saveActiveSessionUID(account.uid)

        return AuthenticatedUser(
            uid: account.uid,
            email: account.email,
            displayName: account.fullName,
            provider: account.provider
        )
    }

    func sendPasswordReset(email: String) async throws -> String {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard Self.isValidEmail(normalizedEmail) else {
            throw AuthServiceError.invalidEmail
        }

        #if canImport(FirebaseAuth)
        if firebase.isCloudReady {
            do {
                try await Auth.auth().sendPasswordReset(withEmail: normalizedEmail)
                return "A password reset link has been sent to \(normalizedEmail)."
            } catch {
                throw AuthServiceError.firebaseError(error.localizedDescription)
            }
        }
        #endif

        return "Firebase Auth is not yet configured in this build. Once GoogleService-Info.plist is linked, reset emails will be dispatched to \(normalizedEmail)."
    }

    func completeAppleSignIn(credential: ASAuthorizationAppleIDCredential, rawNonce: String) async throws -> AuthenticatedUser {
        #if canImport(FirebaseAuth)
        if firebase.isCloudReady {
            guard let tokenData = credential.identityToken,
                  let idTokenString = String(data: tokenData, encoding: .utf8) else {
                throw AuthServiceError.firebaseError("Unable to read Apple identity token.")
            }
            let firebaseCredential = OAuthProvider.appleCredential(
                withIDToken: idTokenString,
                rawNonce: rawNonce,
                fullName: credential.fullName
            )
            let result = try await Auth.auth().signIn(with: firebaseCredential)
            let user = result.user
            let formattedName = PersonNameComponentsFormatter().string(from: credential.fullName ?? PersonNameComponents())
            let displayName = user.displayName ?? (formattedName.isEmpty ? "LeanLife Member" : formattedName)
            return AuthenticatedUser(
                uid: user.uid,
                email: user.email ?? credential.email ?? "",
                displayName: displayName,
                provider: "apple"
            )
        }
        #endif

        let appleUID = "apple_\(credential.user)"
        var accounts = persistence.loadLocalAccounts()
        if let existing = accounts.first(where: { $0.uid == appleUID }) {
            persistence.saveActiveSessionUID(existing.uid)
            return AuthenticatedUser(
                uid: existing.uid,
                email: existing.email,
                displayName: existing.fullName,
                provider: "apple"
            )
        }

        let formattedName = PersonNameComponentsFormatter().string(from: credential.fullName ?? PersonNameComponents())
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let name = formattedName.isEmpty ? "Apple Member" : formattedName
        let email = credential.email ?? "\(credential.user.prefix(8))@privaterelay.appleid.com"

        let newAccount = StoredLocalAccount(
            uid: appleUID,
            email: email,
            fullName: name,
            saltHex: "",
            passwordHashHex: "",
            provider: "apple"
        )
        accounts.append(newAccount)
        try persistence.saveLocalAccounts(accounts)
        persistence.saveActiveSessionUID(newAccount.uid)

        return AuthenticatedUser(
            uid: newAccount.uid,
            email: newAccount.email,
            displayName: newAccount.fullName,
            provider: "apple"
        )
    }

    func signInWithGoogle() async throws -> AuthenticatedUser {
        #if canImport(FirebaseAuth) && canImport(GoogleSignIn)
        guard firebase.isCloudReady,
              let clientID = FirebaseManager.shared.hasGoogleServicePlist ? readClientIDFromPlist() : nil else {
            throw AuthServiceError.googleNotConfigured
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = scene.windows.first?.rootViewController else {
            throw AuthServiceError.firebaseError("No active window available for Google Sign-In.")
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthServiceError.firebaseError("Missing Google ID token.")
        }
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        let authResult = try await Auth.auth().signIn(with: credential)
        let user = authResult.user
        return AuthenticatedUser(
            uid: user.uid,
            email: user.email ?? "",
            displayName: user.displayName ?? "LeanLife Member",
            provider: "google"
        )
        #else
        throw AuthServiceError.googleNotConfigured
        #endif
    }

    func signOut() throws {
        #if canImport(FirebaseAuth)
        if firebase.isCloudReady {
            try Auth.auth().signOut()
        }
        #endif
        persistence.saveActiveSessionUID(nil)
    }

    func deleteAccount(uid: String) async throws {
        #if canImport(FirebaseAuth)
        if firebase.isCloudReady, let user = Auth.auth().currentUser {
            try await user.delete()
        }
        #endif
        var accounts = persistence.loadLocalAccounts()
        accounts.removeAll { $0.uid == uid }
        try persistence.saveLocalAccounts(accounts)
        persistence.deleteSnapshot(for: uid)
        persistence.saveActiveSessionUID(nil)
    }

    // MARK: - Validation & Nonce Helpers

    static func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
        return email.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func isStrongPassword(_ password: String) -> Bool {
        guard password.count >= 8 else { return false }
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasDigit = password.rangeOfCharacter(from: .decimalDigits) != nil
        return hasLetter && hasDigit
    }

    static func randomNonceString(length: Int = 32) -> String {
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length
        while remaining > 0 {
            var randoms = [UInt8](repeating: 0, count: 16)
            _ = SecRandomCopyBytes(kSecRandomDefault, randoms.count, &randoms)
            for random in randoms where remaining > 0 {
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remaining -= 1
                }
            }
        }
        return result
    }

    static func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    private func readClientIDFromPlist() -> String? {
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path) as? [String: Any] else {
            return nil
        }
        return dict["CLIENT_ID"] as? String
    }
}

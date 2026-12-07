//
//  AuthViewModel.swift
//  LeanLife
//

import AuthenticationServices
import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    var fullName: String = ""
    var email: String = ""
    var password: String = ""
    var confirmPassword: String = ""
    var resetEmail: String = ""

    var isLoading: Bool = false
    var errorMessage: String?
    var resetSuccessMessage: String?

    private var currentAppleNonce: String?
    private let authService = AuthService.shared

    func signIn(using appState: AppState) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.signIn(email: email, password: password)
            await appState.establishSession(for: user)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(using appState: AppState) async {
        errorMessage = nil
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.signUp(fullName: fullName, email: email, password: password)
            await appState.establishSession(for: user)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func sendPasswordReset() async {
        errorMessage = nil
        resetSuccessMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            resetSuccessMessage = try await authService.sendPasswordReset(email: resetEmail)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        let nonce = AuthService.randomNonceString()
        currentAppleNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = AuthService.sha256(nonce)
    }

    func handleAppleCompletion(_ result: Result<ASAuthorization, Error>, using appState: AppState) async {
        errorMessage = nil
        switch result {
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential,
                  let nonce = currentAppleNonce else {
                errorMessage = "Could not verify Apple Sign-In response."
                return
            }
            isLoading = true
            defer { isLoading = false }
            do {
                let user = try await authService.completeAppleSignIn(credential: credential, rawNonce: nonce)
                await appState.establishSession(for: user)
            } catch {
                errorMessage = error.localizedDescription
            }
        case .failure(let error):
            let nsError = error as NSError
            if nsError.code != ASAuthorizationError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }
    }

    func signInWithGoogle(using appState: AppState) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.signInWithGoogle()
            await appState.establishSession(for: user)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

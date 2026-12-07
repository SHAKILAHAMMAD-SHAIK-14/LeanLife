//
//  OnboardingViewModel.swift
//  LeanLife
//

import Foundation
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    enum Step: Int, CaseIterable {
        case basics = 0
        case bodyMetrics = 1
        case goal = 2
        case activity = 3
        case dietAndReview = 4

        var title: String {
            switch self {
            case .basics: return "About You"
            case .bodyMetrics: return "Body & Target"
            case .goal: return "Your Focus"
            case .activity: return "Daily Activity"
            case .dietAndReview: return "Your Daily Plan"
            }
        }
    }

    var currentStep: Step = .basics
    var draftProfile: UserProfile
    var isSaving: Bool = false
    var errorMessage: String?

    init(profile: UserProfile) {
        self.draftProfile = profile
    }

    var progressFraction: Double {
        Double(currentStep.rawValue + 1) / Double(Step.allCases.count)
    }

    var isLastStep: Bool {
        currentStep == .dietAndReview
    }

    var safetyWeightDeltaNote: String? {
        let diff = abs(draftProfile.currentWeightKg - draftProfile.targetWeightKg)
        if draftProfile.goal == .loseWeight && draftProfile.targetWeightKg > draftProfile.currentWeightKg {
            return "Tip: Your target weight is higher than your current weight—consider switching to Build Lean Strength or adjusting your target."
        }
        if diff > 35 {
            return "Longer journeys work best in 4–5 kg milestones. LeanLife will help pace your target safely."
        }
        return nil
    }

    func goNext() {
        errorMessage = nil
        if let next = Step(rawValue: currentStep.rawValue + 1) {
            currentStep = next
        }
    }

    func goBack() {
        errorMessage = nil
        if let prev = Step(rawValue: currentStep.rawValue - 1) {
            currentStep = prev
        }
    }

    func finishOnboarding(using appState: AppState) async {
        errorMessage = nil
        isSaving = true
        defer { isSaving = false }

        do {
            try await appState.completeOnboarding(with: draftProfile)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

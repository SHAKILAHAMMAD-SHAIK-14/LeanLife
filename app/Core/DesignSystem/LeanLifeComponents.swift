//
//  LeanLifeComponents.swift
//  LeanLife
//

import SwiftUI

/// Branded text input field with leading SF Symbol, keyboard configuration, and clear visual hierarchy.
struct LeanLifeTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var systemImage: String
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    var autocapitalization: TextInputAutocapitalization = .sentences

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(LeanLifeTheme.Typography.caption())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                Image(systemName: systemImage)
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .frame(width: 20)
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .textInputAutocapitalization(autocapitalization)
                    .autocorrectionDisabled(keyboardType == .emailAddress)
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
            }
            .padding(.horizontal, LeanLifeTheme.Spacing.md)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(LeanLifeTheme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .stroke(LeanLifeTheme.Colors.border, lineWidth: 1)
            )
        }
    }
}

/// Branded password input field with visibility toggle.
struct LeanLifeSecureField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var textContentType: UITextContentType = .password
    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(LeanLifeTheme.Typography.caption())
                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .frame(width: 20)
                Group {
                    if isRevealed {
                        TextField(placeholder, text: $text)
                    } else {
                        SecureField(placeholder, text: $text)
                    }
                }
                .textContentType(textContentType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)

                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
                .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
            }
            .padding(.horizontal, LeanLifeTheme.Spacing.md)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(LeanLifeTheme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .stroke(LeanLifeTheme.Colors.border, lineWidth: 1)
            )
        }
    }
}

/// Circular progress ring used for daily calorie balance and goal completion.
struct ProgressRingView: View {
    let progress: Double
    var lineWidth: CGFloat = 14
    var trackColor: Color = LeanLifeTheme.Colors.sageGreen.opacity(0.28)
    var progressColor: Color = LeanLifeTheme.Colors.forestGreen
    let centerTopText: String
    let centerBottomText: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(progressColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.65, dampingFraction: 0.85), value: progress)

            VStack(spacing: 2) {
                Text(centerTopText)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(centerBottomText)
                    .font(.caption)
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            }
            .padding(.horizontal, 12)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(min(max(progress, 0), 1) * 100)) percent")
    }
}

/// Horizontal macro progress indicator.
struct MacroBarView: View {
    let label: String
    let currentGrams: Double
    let targetGrams: Double
    let color: Color

    private var ratio: Double {
        guard targetGrams > 0 else { return 0 }
        return min(max(currentGrams / targetGrams, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                Spacer()
                Text("\(Int(currentGrams)) / \(Int(targetGrams)) g")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.16))
                    Capsule()
                        .fill(color)
                        .frame(width: geometry.size.width * ratio)
                        .animation(.easeOut(duration: 0.45), value: ratio)
                }
            }
            .frame(height: 8)
        }
    }
}

/// Floating toast banner for quick feedback after logging meals, workouts, or water.
struct ToastBannerView: View {
    let message: String
    let systemImage: String

    var body: some View {
        HStack(spacing: LeanLifeTheme.Spacing.xs) {
            Image(systemName: systemImage)
                .foregroundStyle(.white)
            Text(message)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(LeanLifeTheme.Colors.solidAccent, in: Capsule())
        .shadow(color: Color.black.opacity(0.16), radius: 12, x: 0, y: 6)
    }
}

/// Brand mark used on Welcome, Auth, and Onboarding headers.
struct LeanLifeLogoMark: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(LeanLifeTheme.heroGradient)
                .frame(width: size, height: size)
                .shadow(color: LeanLifeTheme.Colors.forestGreen.opacity(0.25), radius: 12, x: 0, y: 6)

            Image(systemName: "leaf.fill")
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundStyle(.white)
        }
        .accessibilityHidden(true)
    }
}

/// Transparent breakdown sheet explaining how a user's daily food target is derived from TDEE and goal bounds.
struct CalorieTargetBreakdownSheet: View {
    @Environment(\.dismiss) private var dismiss
    let profile: UserProfile

    private var breakdown: CalorieTargetBreakdown {
        profile.calorieTargetBreakdown
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("DAILY FOOD BUDGET")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                        Text("\(breakdown.dailyTarget) kcal / day")
                            .font(LeanLifeTheme.Typography.metricLarge())
                            .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                        Text("Calculated from your resting metabolism, activity level, and goal adjustment—with safe clinical bounds.")
                            .font(LeanLifeTheme.Typography.caption())
                            .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Step-by-Step Calculation") {
                    LabeledContent("1. Basal Metabolic Rate (BMR)") {
                        Text("\(Int(breakdown.bmr.rounded())) kcal")
                            .monospacedDigit()
                    }
                    LabeledContent("2. Activity Multiplier (\(profile.activityLevel.title))") {
                        Text("× \(String(format: "%.3g", breakdown.activityMultiplier))")
                            .monospacedDigit()
                    }
                    LabeledContent("3. Estimated Maintenance (TDEE)") {
                        Text("\(Int(breakdown.tdee.rounded())) kcal")
                            .fontWeight(.semibold)
                            .monospacedDigit()
                    }
                    LabeledContent("4. Goal Adjustment (\(profile.goal.title))") {
                        Text(profile.goal.adjustmentDisplayText)
                            .foregroundStyle(breakdown.goalAdjustment < 0 ? LeanLifeTheme.Colors.forestGreen : LeanLifeTheme.Colors.textPrimary)
                            .monospacedDigit()
                    }
                    LabeledContent("5. Final Daily Calorie Target") {
                        Text("\(breakdown.dailyTarget) kcal")
                            .fontWeight(.bold)
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            .monospacedDigit()
                    }
                    LabeledContent("6. Workout Calories") {
                        Text("Tracked separately")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(LeanLifeTheme.Colors.success)
                    }
                }

                Section("Validated Inputs") {
                    LabeledContent("Age", value: "\(breakdown.validatedAge) yrs")
                    LabeledContent("Biological Reference", value: profile.sex.title)
                    LabeledContent("Height", value: profile.formattedHeight())
                    LabeledContent("Current Weight", value: profile.formattedWeight(breakdown.validatedWeightKg))
                }

                Section("Guardrails & Workout Policy") {
                    Label {
                        if breakdown.wasClampedToSafeMinimum {
                            Text("Adjusted up to the \(breakdown.minimumSafeCalories) kcal safe minimum floor to prevent overly restrictive intake.")
                        } else if breakdown.wasClampedToSafeMaximum {
                            Text("Capped at \(breakdown.maximumSafeCalories) kcal.")
                        } else {
                            Text("Within safe bounds (\(breakdown.minimumSafeCalories)–\(breakdown.maximumSafeCalories) kcal/day).")
                        }
                    } icon: {
                        Image(systemName: "shield.checkered")
                            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    }
                    .font(.subheadline)

                    Label {
                        Text("Logged workouts are tracked separately and not automatically added back to your food budget, because your TDEE already reflects your \(profile.activityLevel.title.lowercased()) baseline.")
                    } icon: {
                        Image(systemName: "figure.run")
                            .foregroundStyle(LeanLifeTheme.Colors.success)
                    }
                    .font(.subheadline)
                }
            }
            .navigationTitle("How Target Is Calculated")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

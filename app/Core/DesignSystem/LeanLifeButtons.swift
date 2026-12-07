//
//  LeanLifeButtons.swift
//  LeanLife
//

import SwiftUI

/// Primary Forest Green full-width action button with subtle scale feedback and loading state.
struct PrimaryForestButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .font(.subheadline.weight(.semibold))
                    }
                    Text(title)
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(LeanLifeTheme.heroGradient)
            )
            .opacity(isDisabled || isLoading ? 0.55 : 1.0)
        }
        .buttonStyle(ScalePressButtonStyle())
        .disabled(isDisabled || isLoading)
        .accessibilityLabel(title)
    }
}

/// Secondary light-green surface button with Forest Green typography.
struct SecondarySageButton: View {
    let title: String
    var systemImage: String? = nil
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .semibold))
            }
            .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(LeanLifeTheme.Colors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                            .stroke(LeanLifeTheme.Colors.sageGreen.opacity(0.6), lineWidth: 1)
                    )
            )
            .opacity(isDisabled ? 0.55 : 1.0)
        }
        .buttonStyle(ScalePressButtonStyle())
        .disabled(isDisabled)
        .accessibilityLabel(title)
    }
}

/// Compact pill chip used for filters and quick actions.
struct LeanLifeChipButton: View {
    let title: String
    var systemImage: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption.weight(.semibold))
                }
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? .white : LeanLifeTheme.Colors.textPrimary)
            .background(
                Capsule()
                    .fill(isSelected ? LeanLifeTheme.Colors.solidAccent : LeanLifeTheme.Colors.surfaceElevated)
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : LeanLifeTheme.Colors.border, lineWidth: 1)
            )
        }
        .buttonStyle(ScalePressButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Social sign-in styled button for Apple or Google authentication options.
struct SocialAuthButton: View {
    enum Provider {
        case apple
        case google

        var title: String {
            switch self {
            case .apple: return "Continue with Apple"
            case .google: return "Continue with Google"
            }
        }

        var iconName: String {
            switch self {
            case .apple: return "apple.logo"
            case .google: return "g.circle.fill"
            }
        }
    }

    let provider: Provider
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: LeanLifeTheme.Spacing.xs) {
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: provider.iconName)
                        .font(.title3)
                    Text(provider.title)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                }
            }
            .foregroundStyle(provider == .apple ? Color(.systemBackground) : LeanLifeTheme.Colors.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .fill(provider == .apple ? LeanLifeTheme.Colors.textPrimary : LeanLifeTheme.Colors.surfaceElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                    .stroke(LeanLifeTheme.Colors.border, lineWidth: provider == .apple ? 0 : 1)
            )
        }
        .buttonStyle(ScalePressButtonStyle())
        .disabled(isLoading)
    }
}

struct ScalePressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

//
//  LeanLifeCards.swift
//  LeanLife
//

import SwiftUI

/// Standard rounded surface container with subtle border and optional elevation.
struct LeanLifeCard<Content: View>: View {
    var backgroundColor: Color = LeanLifeTheme.Colors.surface
    var padding: CGFloat = LeanLifeTheme.Spacing.md
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.lg, style: .continuous)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.lg, style: .continuous)
                    .stroke(LeanLifeTheme.Colors.border.opacity(0.75), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 4)
    }
}

/// Compact KPI tile used in dashboards and progress reports.
struct MetricSummaryCard: View {
    let title: String
    let value: String
    let subtitle: String
    let systemImage: String
    var accentColor: Color = LeanLifeTheme.Colors.forestGreen

    var body: some View {
        LeanLifeCard(backgroundColor: LeanLifeTheme.Colors.surfaceElevated) {
            VStack(alignment: .leading, spacing: LeanLifeTheme.Spacing.xs) {
                HStack {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accentColor)
                        .frame(width: 30, height: 30)
                        .background(accentColor.opacity(0.12), in: Circle())
                    Spacer()
                }
                Text(value)
                    .font(LeanLifeTheme.Typography.metricMedium())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(title)
                    .font(LeanLifeTheme.Typography.caption())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(accentColor)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Consistent section header with optional trailing action.
struct SectionHeaderView: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(LeanLifeTheme.Typography.sectionTitle())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(LeanLifeTheme.Typography.caption())
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
            }
        }
    }
}

/// Reusable empty state card with icon, explanation, and optional CTA.
struct EmptyStateCard: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        LeanLifeCard {
            VStack(spacing: LeanLifeTheme.Spacing.sm) {
                Image(systemName: systemImage)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                    .frame(width: 58, height: 58)
                    .background(LeanLifeTheme.Colors.sageGreen.opacity(0.28), in: Circle())

                Text(title)
                    .font(LeanLifeTheme.Typography.cardTitle())
                    .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(LeanLifeTheme.Typography.subheadline())
                    .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)

                if let actionTitle, let action {
                    Button(actionTitle, action: action)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(LeanLifeTheme.Colors.solidAccent, in: Capsule())
                        .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, LeanLifeTheme.Spacing.sm)
        }
    }
}

/// Inline status banner for errors, warnings, info, or success feedback.
struct StatusBannerView: View {
    enum Style {
        case info
        case success
        case warning
        case error

        var tint: Color {
            switch self {
            case .info: return LeanLifeTheme.Colors.forestGreen
            case .success: return LeanLifeTheme.Colors.success
            case .warning: return LeanLifeTheme.Colors.warning
            case .error: return LeanLifeTheme.Colors.error
            }
        }

        var icon: String {
            switch self {
            case .info: return "info.circle.fill"
            case .success: return "checkmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .error: return "xmark.octagon.fill"
            }
        }
    }

    let style: Style
    let message: String
    var onDismiss: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: LeanLifeTheme.Spacing.xs) {
            Image(systemName: style.icon)
                .foregroundStyle(style.tint)
                .padding(.top, 2)
            Text(message)
                .font(LeanLifeTheme.Typography.subheadline())
                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                }
                .accessibilityLabel("Dismiss message")
            }
        }
        .padding(LeanLifeTheme.Spacing.sm)
        .background(style.tint.opacity(0.11), in: RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: LeanLifeTheme.Radius.md, style: .continuous)
                .stroke(style.tint.opacity(0.28), lineWidth: 1)
        )
    }
}

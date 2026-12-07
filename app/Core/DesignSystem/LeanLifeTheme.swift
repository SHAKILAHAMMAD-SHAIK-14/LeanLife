//
//  LeanLifeTheme.swift
//  LeanLife
//

import SwiftUI
import UIKit

/// Centralized design system tokens for LeanLife, supporting both Light and Dark appearances.
enum LeanLifeTheme {

    // MARK: - Brand & Semantic Colors

    enum Colors {
        /// Primary brand Emerald (#0F7657 in light, luminous mint-emerald #2EB88A in dark).
        static let forestGreen = Color.adaptive(lightHex: 0x0F7657, darkHex: 0x2EB88A)

        /// Deep Emerald for gradients and pressed states.
        static let deepForest = Color.adaptive(lightHex: 0x09523D, darkHex: 0x0E5C44)

        /// High-contrast fill for white-text pills, chips, and hero icons across light & dark modes.
        static let solidAccent = Color.adaptive(lightHex: 0x0F7657, darkHex: 0x16805E)

        /// Secondary fresh seafoam sage accent.
        static let sageGreen = Color.adaptive(lightHex: 0x7CC4A6, darkHex: 0x4A9B7D)

        /// Primary screen background (#F6F8F7 crisp alabaster in light, #0B110E deep slate-emerald in dark).
        static let background = Color.adaptive(lightHex: 0xF6F8F7, darkHex: 0x0B110E)

        /// Tinted highlight surface for hero cards and banners (#EAF4EE in light, #14211B in dark).
        static let surface = Color.adaptive(lightHex: 0xEAF4EE, darkHex: 0x14211B)

        /// Elevated card surface (#FFFFFF crisp white on alabaster in light, #1A2721 in dark).
        static let surfaceElevated = Color.adaptive(lightHex: 0xFFFFFF, darkHex: 0x1A2721)

        /// Subtle hairline border tint for cards and inputs.
        static let border = Color.adaptive(lightHex: 0xD9E6DF, darkHex: 0x283A31)

        /// Primary text (#121C18 deep charcoal in light, #F3F7F5 off-white in dark).
        static let textPrimary = Color.adaptive(lightHex: 0x121C18, darkHex: 0xF3F7F5)

        /// Secondary text (#5B6B63 slate-sage in light, #9EB0A6 in dark).
        static let textSecondary = Color.adaptive(lightHex: 0x5B6B63, darkHex: 0x9EB0A6)

        // Semantic & Macro Accents
        static let success = Color.adaptive(lightHex: 0x169C64, darkHex: 0x3DD694)
        static let warning = Color.adaptive(lightHex: 0xE07A1F, darkHex: 0xF59E42)
        static let error = Color.adaptive(lightHex: 0xD63B3B, darkHex: 0xF26D6D)
        static let hydration = Color.adaptive(lightHex: 0x0E86D4, darkHex: 0x4FB3F6)
        static let protein = Color.adaptive(lightHex: 0x0D9488, darkHex: 0x2DD4BF)
        static let carbs = Color.adaptive(lightHex: 0xE07A1F, darkHex: 0xF6A44C)
        static let fat = Color.adaptive(lightHex: 0x7C5CFA, darkHex: 0xA78BFA)
    }

    // MARK: - Spacing & Layout

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let pill: CGFloat = 999
    }

    // MARK: - Typography

    enum Typography {
        static func heroTitle() -> Font {
            .system(.largeTitle, design: .rounded, weight: .bold)
        }

        static func screenTitle() -> Font {
            .system(.title2, design: .rounded, weight: .bold)
        }

        static func sectionTitle() -> Font {
            .system(.title3, design: .rounded, weight: .semibold)
        }

        static func cardTitle() -> Font {
            .system(.headline, design: .rounded, weight: .semibold)
        }

        static func metricLarge() -> Font {
            .system(size: 34, weight: .bold, design: .rounded)
        }

        static func metricMedium() -> Font {
            .system(size: 22, weight: .bold, design: .rounded)
        }

        static func body() -> Font {
            .system(.body, design: .default)
        }

        static func subheadline() -> Font {
            .system(.subheadline, design: .default)
        }

        static func caption() -> Font {
            .system(.caption, design: .default, weight: .medium)
        }
    }

    // MARK: - Shadows & Gradients

    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [Colors.solidAccent, Colors.deepForest],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var softSurfaceGradient: LinearGradient {
        LinearGradient(
            colors: [Colors.surface, Colors.sageGreen.opacity(0.22)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Adaptive Color Helpers

private extension Color {
    static func adaptive(lightHex: UInt32, darkHex: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? darkHex : lightHex
            return UIColor(hex: hex)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

extension View {
    /// Applies the standard LeanLife page background across the safe area.
    func leanLifeScreenBackground() -> some View {
        background(LeanLifeTheme.Colors.background.ignoresSafeArea())
    }
}

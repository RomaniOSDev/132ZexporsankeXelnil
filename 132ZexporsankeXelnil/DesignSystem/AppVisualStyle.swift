//
//  AppVisualStyle.swift
//  132ZexporsankeXelnil
//

import SwiftUI

enum AppStyle {
    static let cardCorner: CGFloat = 18
    static let cardCornerSmall: CGFloat = 14

    static var screenGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.appSurface.opacity(0.42),
                Color.appBackground,
                Color.appBackground.opacity(0.96)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var glowPrimary: RadialGradient {
        RadialGradient(
            colors: [Color.appPrimary.opacity(0.16), Color.clear],
            center: .topLeading,
            startRadius: 10,
            endRadius: 360
        )
    }

    static var glowAccent: RadialGradient {
        RadialGradient(
            colors: [Color.appAccent.opacity(0.12), Color.clear],
            center: .bottomTrailing,
            startRadius: 30,
            endRadius: 320
        )
    }

    static var cardFace: LinearGradient {
        LinearGradient(
            colors: [
                Color.appSurface.opacity(1),
                Color.appSurface.opacity(0.68)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var cardRim: LinearGradient {
        LinearGradient(
            colors: [
                Color.appPrimary.opacity(0.45),
                Color.appAccent.opacity(0.32),
                Color.appPrimary.opacity(0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var primaryButtonFill: LinearGradient {
        LinearGradient(
            colors: [Color.appPrimary, Color.appPrimary.opacity(0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var secondaryButtonFill: LinearGradient {
        LinearGradient(
            colors: [
                Color.appSurface.opacity(0.95),
                Color.appSurface.opacity(0.65)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var toolbarFill: LinearGradient {
        LinearGradient(
            colors: [
                Color.appSurface.opacity(0.72),
                Color.appBackground.opacity(0.9)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var tabBarFill: LinearGradient {
        LinearGradient(
            colors: [
                Color.appSurface.opacity(0.98),
                Color.appSurface.opacity(0.78)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static func depthShadow(elevated: Bool) -> (color: Color, radius: CGFloat, y: CGFloat) {
        elevated
            ? (Color.black.opacity(0.48), 16, 10)
            : (Color.black.opacity(0.22), 6, 4)
    }

    static func accentGlowShadow(elevated: Bool) -> (color: Color, radius: CGFloat, y: CGFloat) {
        elevated
            ? (Color.appPrimary.opacity(0.18), 12, 4)
            : (Color.appPrimary.opacity(0.06), 4, 2)
    }
}

struct AppScreenBackgroundView: View {
    var body: some View {
        ZStack {
            AppStyle.screenGradient
            AppStyle.glowPrimary
            AppStyle.glowAccent
        }
        .ignoresSafeArea()
    }
}

struct AppCardBackground: View {
    var cornerRadius: CGFloat
    var elevated: Bool

    init(cornerRadius: CGFloat = AppStyle.cardCorner, elevated: Bool = true) {
        self.cornerRadius = cornerRadius
        self.elevated = elevated
    }

    var body: some View {
        let d = AppStyle.depthShadow(elevated: elevated)
        let g = AppStyle.accentGlowShadow(elevated: elevated)
        return RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AppStyle.cardFace)
            .shadow(color: d.color, radius: d.radius, x: 0, y: d.y)
            .shadow(color: g.color, radius: g.radius, x: 0, y: g.y)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppStyle.cardRim, lineWidth: 1)
            )
    }
}

extension View {
    func appScreenBackground() -> some View {
        background(AppScreenBackgroundView())
    }

    func appNavigationBarStyle() -> some View {
        toolbarBackground(AppStyle.toolbarFill, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    func appCardShell(cornerRadius: CGFloat = AppStyle.cardCorner, elevated: Bool = true) -> some View {
        background(AppCardBackground(cornerRadius: cornerRadius, elevated: elevated))
    }
}

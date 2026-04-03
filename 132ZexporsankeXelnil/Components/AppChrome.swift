//
//  AppChrome.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct PrimaryProminentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(Color.appTextPrimary)
            .frame(minHeight: 48)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppStyle.primaryButtonFill)
                    .shadow(color: Color.black.opacity(0.35), radius: configuration.isPressed ? 4 : 10, x: 0, y: configuration.isPressed ? 2 : 6)
                    .shadow(color: Color.appAccent.opacity(configuration.isPressed ? 0.15 : 0.35), radius: configuration.isPressed ? 4 : 12, x: 0, y: 0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.appTextPrimary.opacity(0.35), Color.appAccent.opacity(0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.18), value: configuration.isPressed)
    }
}

struct SecondarySurfaceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.appTextPrimary)
            .frame(minHeight: 48)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppStyle.secondaryButtonFill)
                    .shadow(color: Color.black.opacity(0.32), radius: configuration.isPressed ? 4 : 8, x: 0, y: configuration.isPressed ? 2 : 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppStyle.cardRim, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct ScreenScrollContainer<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView {
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        }
        .scrollIndicators(.hidden)
        .scrollContentBackground(.hidden)
    }
}

extension View {
    func adaptiveSingleLineButtonText() -> some View {
        lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

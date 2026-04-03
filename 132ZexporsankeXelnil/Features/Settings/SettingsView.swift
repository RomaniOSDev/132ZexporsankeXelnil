//
//  SettingsView.swift
//  132ZexporsankeXelnil
//

import StoreKit
import SwiftUI

struct SettingsView: View {
    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text("Support & legal")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.appTextSecondary)
                    .tracking(0.8)

                settingsRow(title: "Rate App", subtitle: "Share feedback on the App Store") {
                    rateApp()
                }

                settingsRow(title: AppExternalLink.privacyPolicy.displayTitle, subtitle: "How we handle data") {
                    openPrivacyPolicy()
                }

                settingsRow(title: AppExternalLink.termsOfUse.displayTitle, subtitle: "Rules for using the app") {
                    openTermsOfUse()
                }
            }
        }
        .appScreenBackground()
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }

    private func settingsRow(title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                        .multilineTextAlignment(.leading)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                SettingsChevronGlyph()
                    .frame(width: 10, height: 16)
            }
            .padding(16)
            .appCardShell()
        }
        .buttonStyle(.plain)
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: AppExternalLink.privacyPolicy.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func openTermsOfUse() {
        if let url = URL(string: AppExternalLink.termsOfUse.rawValue) {
            UIApplication.shared.open(url)
        }
    }
}

private struct SettingsChevronGlyph: View {
    var body: some View {
        Canvas { context, size in
            var p = Path()
            p.move(to: CGPoint(x: size.width * 0.15, y: size.height * 0.12))
            p.addLine(to: CGPoint(x: size.width * 0.82, y: size.height * 0.5))
            p.addLine(to: CGPoint(x: size.width * 0.15, y: size.height * 0.88))
            context.stroke(p, with: .color(Color.appPrimary), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

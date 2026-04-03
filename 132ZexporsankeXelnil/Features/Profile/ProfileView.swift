//
//  ProfileView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: GameProgressStore
    @State private var showResetConfirm = false

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 18) {
                Text("Overview")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)

                VStack(spacing: 12) {
                    statCard(title: "Total play time", value: formattedDuration(store.totalPlaySeconds))
                    statCard(title: "Stages finished", value: "\(store.activitiesPlayed)")
                    statCard(title: "Stars collected", value: "\(store.grandTotalStars())")
                }

                NavigationLink {
                    SettingsView()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Settings")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.appTextPrimary)
                            Text("Rate app, privacy, and terms")
                                .font(.caption)
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        Spacer()
                        ProfileSettingsChevron()
                            .frame(width: 10, height: 16)
                    }
                    .padding(16)
                    .appCardShell()
                }
                .buttonStyle(.plain)

                Text("Milestones")
                    .font(.headline)
                    .foregroundStyle(Color.appTextSecondary)

                VStack(spacing: 10) {
                    ForEach(store.achievements()) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(item.unlocked ? Color.appAccent : Color.appTextSecondary.opacity(0.35))
                                .frame(width: 12, height: 12)
                                .shadow(color: item.unlocked ? Color.appAccent.opacity(0.55) : .clear, radius: 6, x: 0, y: 2)
                                .padding(.top, 4)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.appTextPrimary)
                                Text(item.detail)
                                    .font(.caption)
                                    .foregroundStyle(Color.appTextSecondary)
                            }
                            Spacer()
                            Text(item.unlocked ? "Unlocked" : "Locked")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(item.unlocked ? Color.appAccent : Color.appTextSecondary)
                        }
                        .padding(12)
                        .appCardShell(cornerRadius: 14)
                    }
                }

                Button {
                    showResetConfirm = true
                } label: {
                    Text("Reset All Progress")
                        .adaptiveSingleLineButtonText()
                }
                .buttonStyle(SecondarySurfaceButtonStyle())
                .padding(.top, 8)
            }
        }
        .appScreenBackground()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
        .alert("Reset everything?", isPresented: $showResetConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                store.resetAllProgress()
            }
        } message: {
            Text("This clears stars, unlocks, and statistics. Onboarding will show again.")
        }
    }

    private func statCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.appTextPrimary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardShell(cornerRadius: 16)
    }

    private func formattedDuration(_ interval: TimeInterval) -> String {
        guard interval > 0 else { return "0m" }
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .full
        return formatter.string(from: interval) ?? "0m"
    }
}

private struct ProfileSettingsChevron: View {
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

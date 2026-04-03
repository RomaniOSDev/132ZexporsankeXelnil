//
//  ActivityResultView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct ActivityResultView: View {
    @EnvironmentObject private var store: GameProgressStore
    let address: LevelAddress
    let outcome: ActivitySessionOutcome
    let freshAchievementIDs: [String]
    @Binding var path: NavigationPath

    @State private var bannerOffset: CGFloat = -180
    @State private var bannerVisible = false

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 18) {
                Text("Stage Complete")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)

                AnimatedResultStars(total: outcome.starsEarned)
                    .padding(.vertical, 6)

                VStack(alignment: .leading, spacing: 10) {
                    statLine(title: "Time", value: formattedDuration(outcome.durationSeconds))
                    statLine(title: scoreHeading, value: scoreDetail)
                    statLine(title: "Outcome", value: outcome.won ? "Success" : "Needs practice")
                }
                .padding(16)
                .appCardShell(cornerRadius: 16)

                VStack(spacing: 12) {
                    if hasNextLevel {
                        Button(action: goNext) {
                            Text("Next Level")
                                .adaptiveSingleLineButtonText()
                        }
                        .buttonStyle(PrimaryProminentButtonStyle())
                    }

                    Button(action: retry) {
                        Text("Retry")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(SecondarySurfaceButtonStyle())

                    Button(action: backToLevels) {
                        Text("Back to Levels")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(SecondarySurfaceButtonStyle())
                }
            }
        }
        .appScreenBackground()
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
        .overlay(alignment: .top) {
            achievementBanner
                .offset(y: bannerOffset)
        }
        .onAppear {
            if !freshAchievementIDs.isEmpty {
                bannerVisible = true
                withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
                    bannerOffset = 12
                }
            }
        }
    }

    private var achievementBanner: some View {
        Group {
            if bannerVisible {
                VStack(alignment: .leading, spacing: 6) {
                    Text("New milestone")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.appTextSecondary)
                    ForEach(freshAchievementTitles, id: \.self) { title in
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(Color.appTextPrimary)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppStyle.cardFace)
                        .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 10)
                        .shadow(color: Color.appAccent.opacity(0.55), radius: 20, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppStyle.cardRim, lineWidth: 1.2)
                )
                .padding(.horizontal, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var freshAchievementTitles: [String] {
        let all = store.achievements()
        return freshAchievementIDs.compactMap { id in
            all.first { $0.id == id }?.title
        }
    }

    private var scoreHeading: String {
        switch address.activity {
        case .diceDuel:
            return "Victory margin"
        case .fortunesRoll:
            return "Correct reads"
        case .luckyPath:
            return "Turns used"
        }
    }

    private var scoreDetail: String {
        switch address.activity {
        case .diceDuel:
            return outcome.won ? "\(outcome.score)" : "0"
        case .fortunesRoll:
            return "\(outcome.score) hits"
        case .luckyPath:
            return "\(outcome.score) turns"
        }
    }

    private var hasNextLevel: Bool {
        let nextIndex = address.levelIndex + 1
        guard LevelAddress.validRange.contains(nextIndex) else { return false }
        let next = LevelAddress(activity: address.activity, difficulty: address.difficulty, levelIndex: nextIndex)
        return store.isLevelUnlocked(next)
    }

    private func formattedDuration(_ interval: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: interval) ?? "0s"
    }

    private func statLine(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(Color.appTextSecondary)
            Spacer()
            Text(value)
                .foregroundStyle(Color.appTextPrimary)
                .font(.headline)
        }
    }

    private func goNext() {
        let next = LevelAddress(activity: address.activity, difficulty: address.difficulty, levelIndex: address.levelIndex + 1)
        path.removeLast(2)
        path.append(RouteFactory.activityRoute(for: next))
    }

    private func retry() {
        path.removeLast(2)
        path.append(RouteFactory.activityRoute(for: address))
    }

    private func backToLevels() {
        if path.count >= 2 {
            path.removeLast(2)
        }
    }
}

//
//  ChallengesRootView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct ChallengesRootView: View {
    @EnvironmentObject private var store: GameProgressStore
    @Binding var path: NavigationPath

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 18) {
                Text("Quick Routes")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text("Jump straight into a stage ladder. Difficulty changes the pressure on every activity.")
                    .foregroundStyle(Color.appTextSecondary)
                    .font(.subheadline)

                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(difficulty.displayTitle)
                            .font(.headline)
                            .foregroundStyle(Color.appAccent)
                        ForEach(ActivityKind.allCases, id: \.self) { activity in
                            ChallengeRow(activity: activity, difficulty: difficulty, store: store) {
                                path.append(AppRoute.levelBoard(activity: activity, difficulty: difficulty))
                            }
                        }
                    }
                    .padding(14)
                    .appCardShell(cornerRadius: 16)
                }

                if store.activitiesPlayed == 0 {
                    Text("No runs logged yet. Your stats will light up after the first finish.")
                        .font(.footnote)
                        .foregroundStyle(Color.appTextSecondary)
                }
            }
        }
        .appScreenBackground()
        .navigationTitle("Challenges")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }
}

private struct ChallengeRow: View {
    let activity: ActivityKind
    let difficulty: Difficulty
    let store: GameProgressStore
    var onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(activity.displayTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                    Text("\(store.totalStars(for: activity, difficulty: difficulty)) / \(LevelAddress.levelsPerTrack * 3) stars")
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                }
                Spacer()
                Text("Open")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.appPrimary)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

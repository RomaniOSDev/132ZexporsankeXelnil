//
//  AdventureRootView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct AdventureRootView: View {
    @EnvironmentObject private var store: GameProgressStore
    @Binding var path: NavigationPath
    @State private var difficulty: Difficulty = .easy

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 18) {
                Text("Choose Difficulty")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)

                Picker("Difficulty", selection: $difficulty) {
                    ForEach(Difficulty.allCases, id: \.self) { level in
                        Text(level.displayTitle).tag(level)
                    }
                }
                .pickerStyle(.segmented)
                .tint(Color.appPrimary)

                Text("Activities")
                    .font(.headline)
                    .foregroundStyle(Color.appTextSecondary)

                ForEach(ActivityKind.allCases, id: \.self) { activity in
                    ActivityCard(activity: activity, difficulty: difficulty, store: store) {
                        path.append(AppRoute.levelBoard(activity: activity, difficulty: difficulty))
                    }
                }

                if allTracksComplete {
                    Text("Every trail is cleared at least once. Refine your star totals anytime.")
                        .font(.footnote)
                        .foregroundStyle(Color.appTextSecondary)
                        .padding(.top, 8)
                }
            }
        }
        .appScreenBackground()
        .navigationTitle("Adventure")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }

    private var allTracksComplete: Bool {
        ActivityKind.allCases.allSatisfy { activity in
            Difficulty.allCases.allSatisfy { diff in
                store.allLevelsCompleted(for: activity, difficulty: diff)
            }
        }
    }

}

private struct ActivityCard: View {
    let activity: ActivityKind
    let difficulty: Difficulty
    let store: GameProgressStore
    var onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(activity.displayTitle)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                    Spacer()
                    Text("\(store.totalStars(for: activity, difficulty: difficulty)) stars")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.appAccent)
                }
                Text(activity.shortBlurb)
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ProgressView(value: progressValue)
                    .tint(Color.appAccent)
            }
            .padding(16)
            .appCardShell()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var progressValue: Double {
        let maxStars = LevelAddress.levelsPerTrack * 3
        let earned = store.totalStars(for: activity, difficulty: difficulty)
        return Double(earned) / Double(maxStars)
    }
}

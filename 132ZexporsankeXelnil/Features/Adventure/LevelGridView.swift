//
//  LevelGridView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct LevelGridView: View {
    @EnvironmentObject private var store: GameProgressStore
    let activity: ActivityKind
    let difficulty: Difficulty
    @Binding var path: NavigationPath

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text(difficulty.displayTitle)
                    .font(.headline)
                    .foregroundStyle(Color.appTextSecondary)
                Text(activity.displayTitle)
                    .font(.title.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(LevelAddress.validRange, id: \.self) { level in
                        let address = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
                        LevelCell(address: address, store: store) {
                            open(address)
                        }
                    }
                }
            }
        }
        .appScreenBackground()
        .navigationTitle("Stages")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }

    private func open(_ address: LevelAddress) {
        guard store.isLevelUnlocked(address) else { return }
        switch activity {
        case .diceDuel:
            path.append(AppRoute.diceDuel(address))
        case .fortunesRoll:
            path.append(AppRoute.fortunesRoll(address))
        case .luckyPath:
            path.append(AppRoute.luckyPath(address))
        }
    }
}

private struct LevelCell: View {
    let address: LevelAddress
    let store: GameProgressStore
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Stage \(address.levelIndex)")
                        .font(.headline)
                        .foregroundStyle(Color.appTextPrimary)
                    Spacer()
                    if store.isLevelUnlocked(address) {
                        StarRow(earned: store.stars(for: address), animatedIndex: 3)
                            .scaleEffect(0.82)
                    } else {
                        LockGlyph()
                    }
                }
                Text(store.isLevelUnlocked(address) ? "Tap to play" : "Clear the previous stage")
                    .font(.caption)
                    .foregroundStyle(Color.appTextSecondary)
                    .adaptiveSingleLineButtonText()
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
            .opacity(store.isLevelUnlocked(address) ? 1 : 0.78)
            .appCardShell(cornerRadius: 16, elevated: store.isLevelUnlocked(address))
        }
        .buttonStyle(.plain)
        .disabled(!store.isLevelUnlocked(address))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Stage \(address.levelIndex)"))
        .accessibilityHint(Text(store.isLevelUnlocked(address) ? "Opens activity" : "Locked"))
    }
}

private struct LockGlyph: View {
    var body: some View {
        Canvas { context, size in
            let rect = CGRect(x: 8, y: 10, width: size.width - 16, height: size.height - 14)
            var shackle = Path()
            shackle.addArc(
                center: CGPoint(x: rect.midX, y: rect.minY - 2),
                radius: rect.width * 0.28,
                startAngle: .degrees(200),
                endAngle: .degrees(340),
                clockwise: false
            )
            context.stroke(shackle, with: .color(Color.appTextSecondary), lineWidth: 2)
            let bodyRect = CGRect(x: rect.midX - rect.width * 0.32, y: rect.midY - 6, width: rect.width * 0.64, height: rect.height * 0.55)
            let bodyPath = Path(roundedRect: bodyRect, cornerRadius: 6)
            context.fill(bodyPath, with: .color(Color.appTextSecondary.opacity(0.35)))
            context.stroke(bodyPath, with: .color(Color.appTextSecondary), lineWidth: 1.4)
        }
        .frame(width: 44, height: 36)
    }
}

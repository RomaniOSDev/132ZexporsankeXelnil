//
//  LuckyPathViewModel.swift
//  132ZexporsankeXelnil
//

import Combine
import Foundation

@MainActor
final class LuckyPathViewModel: ObservableObject {
    enum TileKind: Equatable {
        case plain
        case boost
        case setback
        case crossroads
    }

    struct Tile: Identifiable, Equatable {
        let id: Int
        let kind: TileKind
        let label: String
    }

    let address: LevelAddress

    @Published private(set) var tiles: [Tile] = []
    @Published private(set) var position: Int = 0
    @Published private(set) var lastRoll: Int = 1
    @Published private(set) var turnsUsed: Int = 0
    @Published private(set) var isAnimating: Bool = false
    @Published private(set) var status: String = ""
    @Published var chosenBranch: Int = 0

    private let difficulty: Difficulty
    private let pathLength: Int
    let turnBudget: Int
    private let startedAt: Date
    init(address: LevelAddress) {
        self.address = address
        self.difficulty = address.difficulty
        self.startedAt = Date()
        pathLength = Self.length(for: address.difficulty, level: address.levelIndex)
        turnBudget = Self.budget(for: address.difficulty, level: address.levelIndex)
        tiles = Self.buildPath(length: pathLength, difficulty: address.difficulty, levelSeed: address.levelIndex)
        status = "Roll to move along the trail. Reach the banner within \(turnBudget) turns."
    }

    static func length(for difficulty: Difficulty, level: Int) -> Int {
        let base: Int
        switch difficulty {
        case .easy: base = 8
        case .normal: base = 11
        case .hard: base = 14
        }
        return base + min(8, level / 2)
    }

    static func budget(for difficulty: Difficulty, level: Int) -> Int {
        switch difficulty {
        case .easy: return max(24, 34 - level / 2)
        case .normal: return max(22, 30 - level / 3)
        case .hard: return max(22, 32 - level / 2)
        }
    }

    static func buildPath(length: Int, difficulty: Difficulty, levelSeed: Int) -> [Tile] {
        var items: [Tile] = []
        for index in 0..<length {
            let roll = (index * 17 + levelSeed * 3) % 10
            let kind: TileKind
            let label: String
            switch difficulty {
            case .easy:
                if roll == 0 {
                    kind = .setback
                    label = "Slip"
                } else if roll == 1 {
                    kind = .boost
                    label = "Leap"
                } else {
                    kind = .plain
                    label = "Walk"
                }
            case .normal:
                if roll <= 1 {
                    kind = .setback
                    label = "Detour"
                } else if roll <= 3 {
                    kind = .boost
                    label = "Sprint"
                } else if roll == 4 {
                    kind = .crossroads
                    label = "Fork"
                } else {
                    kind = .plain
                    label = "Trail"
                }
            case .hard:
                if roll <= 2 {
                    kind = .setback
                    label = "Hazard"
                } else if roll <= 4 {
                    kind = .boost
                    label = "Surge"
                } else if roll <= 6 {
                    kind = .crossroads
                    label = "Split"
                } else {
                    kind = .plain
                    label = "Ridge"
                }
            }
            items.append(Tile(id: index, kind: kind, label: label))
        }
        return items
    }

    func rollAndAdvance() {
        guard !isAnimating else { return }
        if turnsUsed >= turnBudget {
            status = "Out of turns — trail incomplete."
            return
        }
        if position >= tiles.count - 1 {
            status = "Already at the finish."
            return
        }
        isAnimating = true
        lastRoll = Int.random(in: 1...6)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            self.turnsUsed += 1
            let next = min(self.tiles.count - 1, self.position + self.lastRoll)
            self.position = next
            self.applyTileEffect(at: self.position)
            self.isAnimating = false
        }
    }

    private func applyTileEffect(at index: Int) {
        guard tiles.indices.contains(index) else { return }
        let tile = tiles[index]
        switch tile.kind {
        case .plain:
            status = "Steady pace on \(tile.label.lowercased())."
        case .boost:
            let bonus = difficulty == .hard ? 2 : 1
            position = min(tiles.count - 1, position + bonus)
            status = "\(tile.label): surge forward \(bonus) extra steps."
        case .setback:
            position = max(0, position - (difficulty == .easy ? 1 : 2))
            status = "\(tile.label): pushed back a few steps."
        case .crossroads:
            let delta = chosenBranch % 2 == 0 ? 1 : -1
            position = min(tiles.count - 1, max(0, position + delta))
            status = "\(tile.label): you picked branch \(chosenBranch % 2 + 1)."
        }
    }

    var reachedEnd: Bool {
        position >= tiles.count - 1
    }

    var isFailed: Bool {
        !reachedEnd && turnsUsed >= turnBudget
    }

    func buildOutcome() -> ActivitySessionOutcome? {
        let duration = Date().timeIntervalSince(startedAt)
        if reachedEnd {
            let spare = max(0, turnBudget - turnsUsed)
            let stars: Int
            if spare >= 8 {
                stars = 3
            } else if spare >= 4 {
                stars = 2
            } else {
                stars = 1
            }
            return ActivitySessionOutcome(
                starsEarned: stars,
                score: turnsUsed,
                durationSeconds: duration,
                won: true,
                newlyUnlockedAchievementIDs: []
            )
        }
        if isFailed {
            return ActivitySessionOutcome(
                starsEarned: 0,
                score: turnsUsed,
                durationSeconds: duration,
                won: false,
                newlyUnlockedAchievementIDs: []
            )
        }
        return nil
    }
}

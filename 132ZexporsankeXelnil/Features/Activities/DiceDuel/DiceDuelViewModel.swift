//
//  DiceDuelViewModel.swift
//  132ZexporsankeXelnil
//

import Combine
import Foundation

@MainActor
final class DiceDuelViewModel: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playerTurn
        case playerRolling
        case opponentRolling
        case finished(playerSum: Int, rivalSum: Int)
    }

    let address: LevelAddress

    @Published private(set) var phase: Phase = .intro
    @Published var playerDice: [Int]
    @Published var rivalDice: [Int]
    @Published var heldIndices: Set<Int> = []
    @Published private(set) var rerollsLeft: Int
    @Published private(set) var isRolling: Bool = false
    @Published private(set) var message: String = ""

    private let difficulty: Difficulty
    private let levelIndex: Int
    private let startedAt: Date

    init(address: LevelAddress) {
        self.address = address
        self.difficulty = address.difficulty
        self.levelIndex = address.levelIndex
        self.startedAt = Date()
        let count = Self.diceCount(difficulty: address.difficulty, level: address.levelIndex)
        playerDice = Array(repeating: 1, count: count)
        rivalDice = Array(repeating: 1, count: count)
        rerollsLeft = Self.rerollBudget(difficulty: address.difficulty)
        message = "Drag on the mat or tap Roll to shake the dice."
    }

    static func diceCount(difficulty: Difficulty, level: Int) -> Int {
        let tier = min(3, max(0, (level - 1) / 5))
        switch difficulty {
        case .easy: return min(5, 3 + tier)
        case .normal: return min(5, 4 + min(1, tier))
        case .hard: return 5
        }
    }

    static func rerollBudget(difficulty: Difficulty) -> Int {
        switch difficulty {
        case .easy: return 2
        case .normal: return 2
        case .hard: return 2
        }
    }

    func beginMatch() {
        guard case .intro = phase else { return }
        phase = .playerTurn
        performPlayerRoll(initial: true)
    }

    func toggleHold(at index: Int) {
        guard case .playerTurn = phase, !isRolling else { return }
        guard playerDice.indices.contains(index) else { return }
        if heldIndices.contains(index) {
            heldIndices.remove(index)
        } else {
            heldIndices.insert(index)
        }
    }

    func rollPlayerDice() {
        guard case .playerTurn = phase, !isRolling else { return }
        if rerollsLeft <= 0 {
            message = "No rerolls left. Tap Stand to finish your turn."
            return
        }
        performPlayerRoll(initial: false)
    }

    func standPat() {
        guard case .playerTurn = phase, !isRolling else { return }
        Task { await runOpponent() }
    }

    private func performPlayerRoll(initial: Bool) {
        isRolling = true
        message = initial ? "First roll..." : "Rerolling open dice..."
        let indicesToRoll = initial ? Set(playerDice.indices) : Set(playerDice.indices).subtracting(heldIndices)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            for i in self.playerDice.indices {
                if indicesToRoll.contains(i) {
                    self.playerDice[i] = Int.random(in: 1...6)
                }
            }
            if !initial {
                self.rerollsLeft = max(0, self.rerollsLeft - 1)
            }
            self.isRolling = false
            if self.rerollsLeft == 0 {
                self.message = "Final values locked. Tap Stand to reveal the rival hand."
            } else {
                self.message = "Toggle dice to keep, then Roll or Stand."
            }
        }
    }

    private func runOpponent() async {
        phase = .opponentRolling
        isRolling = true
        message = "Rival is rolling..."
        rivalDice = rivalDice.map { _ in Int.random(in: 1...6) }
        var budget = Self.rerollBudget(difficulty: difficulty)
        while budget > 0 {
            try? await Task.sleep(nanoseconds: 450_000_000)
            let hold = Self.aiHoldIndices(dice: rivalDice, difficulty: difficulty, passIndex: 3 - budget)
            for i in rivalDice.indices where !hold.contains(i) {
                rivalDice[i] = Int.random(in: 1...6)
            }
            budget -= 1
        }
        try? await Task.sleep(nanoseconds: 300_000_000)
        isRolling = false
        let pSum = playerDice.reduce(0, +)
        let rSum = rivalDice.reduce(0, +)
        phase = .finished(playerSum: pSum, rivalSum: rSum)
        if pSum > rSum {
            message = "You win this showdown."
        } else if pSum < rSum {
            message = "The rival takes the round."
        } else {
            message = "Dead heat — narrow margin needed next time."
        }
    }

    static func aiHoldIndices(dice: [Int], difficulty: Difficulty, passIndex: Int) -> Set<Int> {
        var hold: Set<Int> = []
        switch difficulty {
        case .easy:
            for (i, v) in dice.enumerated() where v >= 5 {
                hold.insert(i)
            }
            if hold.isEmpty, let idx = dice.enumerated().max(by: { $0.element < $1.element })?.offset {
                hold.insert(idx)
            }
            if passIndex == 1, Bool.random() {
                hold.removeAll()
            }
        case .normal:
            let counts = Dictionary(grouping: dice.enumerated().map { $0 }, by: { $0.element })
            if let triple = counts.first(where: { $0.value.count >= 3 }) {
                triple.value.forEach { hold.insert($0.offset) }
            }
            for (i, v) in dice.enumerated() where v >= 4 {
                hold.insert(i)
            }
        case .hard:
            let sorted = dice.enumerated().sorted { $0.element > $1.element }
            let take = min(4, sorted.count)
            for pair in sorted.prefix(take) {
                hold.insert(pair.offset)
            }
        }
        return hold
    }

    func buildOutcome() -> ActivitySessionOutcome? {
        guard case let .finished(playerSum, rivalSum) = phase else { return nil }
        let won = playerSum > rivalSum
        let margin = abs(playerSum - rivalSum)
        let stars: Int
        if won {
            if margin >= 6 {
                stars = 3
            } else if margin >= 3 {
                stars = 2
            } else {
                stars = 1
            }
        } else if playerSum == rivalSum {
            stars = 1
        } else {
            stars = 0
        }
        let duration = Date().timeIntervalSince(startedAt)
        return ActivitySessionOutcome(
            starsEarned: stars,
            score: won ? margin : 0,
            durationSeconds: duration,
            won: won,
            newlyUnlockedAchievementIDs: []
        )
    }
}

//
//  FortunesRollViewModel.swift
//  132ZexporsankeXelnil
//

import Combine
import Foundation

@MainActor
final class FortunesRollViewModel: ObservableObject {
    enum Prediction: String, CaseIterable, Identifiable, Hashable {
        case low
        case high

        var id: String { rawValue }

        var label: String {
            switch self {
            case .low: return "Low (≤ target)"
            case .high: return "High (> target)"
            }
        }
    }

    enum Step {
        case choose
        case revealing
        case roundSummary
        case complete
    }

    let address: LevelAddress

    @Published private(set) var step: Step = .choose
    @Published private(set) var roundIndex: Int = 0
    @Published private(set) var diceValues: [Int] = []
    @Published var selectedPrediction: Prediction?
    @Published private(set) var targetThreshold: Int = 7
    @Published private(set) var correctCount: Int = 0
    @Published private(set) var isSuspense: Bool = false
    @Published private(set) var lastVerdict: String = ""

    private let difficulty: Difficulty
    let totalRounds: Int
    private let dicePerRound: Int
    private let startedAt: Date

    init(address: LevelAddress) {
        self.address = address
        self.difficulty = address.difficulty
        self.startedAt = Date()
        totalRounds = Self.rounds(difficulty: address.difficulty, level: address.levelIndex)
        dicePerRound = Self.diceCount(difficulty: address.difficulty)
        targetThreshold = Self.threshold(difficulty: address.difficulty, level: address.levelIndex)
        lastVerdict = "Pick Low or High, then reveal the roll."
    }

    static func rounds(difficulty: Difficulty, level: Int) -> Int {
        let base: Int
        switch difficulty {
        case .easy: base = 4
        case .normal: base = 5
        case .hard: base = 6
        }
        return min(12, base + min(5, level / 3))
    }

    static func diceCount(difficulty: Difficulty) -> Int {
        switch difficulty {
        case .easy: return 2
        case .normal: return 3
        case .hard: return 4
        }
    }

    static func threshold(difficulty: Difficulty, level: Int) -> Int {
        let base: Int
        switch difficulty {
        case .easy: base = 6
        case .normal: base = 7
        case .hard: base = 8
        }
        return min(12, base + min(3, level / 5))
    }

    func commitPrediction() {
        guard step == .choose, selectedPrediction != nil else { return }
        step = .revealing
        revealSequence()
    }

    private func revealSequence() {
        isSuspense = true
        diceValues = Array(repeating: 1, count: dicePerRound)
        let finalValues = (0..<dicePerRound).map { _ in Int.random(in: 1...6) }
        for index in diceValues.indices {
            let delay = 0.28 * Double(index)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                self.diceValues[index] = finalValues[index]
                if index == finalValues.indices.last {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        self.finishRound(final: finalValues)
                    }
                }
            }
        }
    }

    private func finishRound(final: [Int]) {
        diceValues = final
        isSuspense = false
        let sum = final.reduce(0, +)
        guard let prediction = selectedPrediction else {
            lastVerdict = "No prediction recorded."
            step = .roundSummary
            return
        }
        let isHigh = sum > targetThreshold
        let matches = (prediction == .high && isHigh) || (prediction == .low && !isHigh)
        if matches {
            correctCount += 1
            lastVerdict = "Correct read on a sum of \(sum)."
        } else {
            lastVerdict = "Missed call — sum was \(sum)."
        }
        step = .roundSummary
    }

    func advanceRound() {
        guard step == .roundSummary else { return }
        roundIndex += 1
        selectedPrediction = nil
        if roundIndex >= totalRounds {
            step = .complete
            lastVerdict = summaryLine()
        } else {
            step = .choose
            lastVerdict = "Round \(roundIndex + 1) of \(totalRounds). Choose again."
        }
    }

    private func summaryLine() -> String {
        let ratio = Double(correctCount) / Double(max(1, totalRounds))
        if ratio >= 0.9 {
            return "Outstanding focus — nearly perfect."
        }
        if ratio >= 0.6 {
            return "Solid instincts across the set."
        }
        if ratio >= 0.4 {
            return "A few reads were off, but you stayed in it."
        }
        return "Tough stretch — try another pass."
    }

    func buildOutcome() -> ActivitySessionOutcome? {
        guard step == .complete else { return nil }
        let ratio = Double(correctCount) / Double(max(1, totalRounds))
        let stars: Int
        if ratio >= 0.9 {
            stars = 3
        } else if ratio >= 0.6 {
            stars = 2
        } else if ratio >= 0.4 {
            stars = 1
        } else {
            stars = 0
        }
        let duration = Date().timeIntervalSince(startedAt)
        let won = stars >= 2
        return ActivitySessionOutcome(
            starsEarned: stars,
            score: correctCount,
            durationSeconds: duration,
            won: won,
            newlyUnlockedAchievementIDs: []
        )
    }
}

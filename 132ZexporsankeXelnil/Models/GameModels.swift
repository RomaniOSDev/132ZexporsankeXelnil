//
//  GameModels.swift
//  132ZexporsankeXelnil
//

import Foundation

enum ActivityKind: String, CaseIterable, Codable, Hashable {
    case diceDuel
    case fortunesRoll
    case luckyPath

    var displayTitle: String {
        switch self {
        case .diceDuel: return "Dice Duel"
        case .fortunesRoll: return "Fortune's Roll"
        case .luckyPath: return "Lucky Path"
        }
    }

    var shortBlurb: String {
        switch self {
        case .diceDuel: return "Hold, reroll, and outscore your rival."
        case .fortunesRoll: return "Predict each reveal and chase a perfect streak."
        case .luckyPath: return "Roll along the trail and reach the finish."
        }
    }
}

enum Difficulty: String, CaseIterable, Codable, Hashable {
    case easy
    case normal
    case hard

    var displayTitle: String {
        switch self {
        case .easy: return "Easy"
        case .normal: return "Normal"
        case .hard: return "Hard"
        }
    }
}

struct LevelAddress: Hashable {
    let activity: ActivityKind
    let difficulty: Difficulty
    let levelIndex: Int

    /// Stages per activity × difficulty track (sequential unlock).
    static let levelsPerTrack = 18
    static let validRange = 1...levelsPerTrack

    var storageKey: String {
        "\(activity.rawValue)_\(difficulty.rawValue)_\(levelIndex)"
    }
}

struct ActivitySessionOutcome: Hashable {
    let starsEarned: Int
    let score: Int
    let durationSeconds: TimeInterval
    let won: Bool
    let newlyUnlockedAchievementIDs: [String]
}

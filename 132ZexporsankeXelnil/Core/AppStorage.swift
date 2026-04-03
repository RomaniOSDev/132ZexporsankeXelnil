//
//  AppStorage.swift
//  132ZexporsankeXelnil
//

import Combine
import Foundation

@MainActor
final class GameProgressStore: ObservableObject {
    private enum Keys {
        static let hasSeenOnboarding = "gx.hasSeenOnboarding"
        static let starsMap = "gx.starsMap"
        static let totalPlaySeconds = "gx.totalPlaySeconds"
        static let activitiesPlayed = "gx.activitiesPlayed"
        static let perfectStreakFortune = "gx.perfectStreakFortune"
        static let bestDuelMargin = "gx.bestDuelMargin"
        static let fastestPathTurns = "gx.fastestPathTurns"
    }

    private let defaults: UserDefaults

    @Published private(set) var hasSeenOnboarding: Bool
    @Published private(set) var starsByLevelKey: [String: Int]
    @Published private(set) var totalPlaySeconds: TimeInterval
    @Published private(set) var activitiesPlayed: Int
    @Published private(set) var perfectStreakFortune: Int
    @Published private(set) var bestDuelMargin: Int
    @Published private(set) var fastestPathTurnsBest: [String: Int]

    private var cancellables: Set<AnyCancellable> = []

    init(userDefaults: UserDefaults = .standard) {
        self.defaults = userDefaults
        hasSeenOnboarding = userDefaults.bool(forKey: Keys.hasSeenOnboarding)
        if let data = userDefaults.data(forKey: Keys.starsMap),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            starsByLevelKey = decoded
        } else {
            starsByLevelKey = [:]
        }
        totalPlaySeconds = userDefaults.double(forKey: Keys.totalPlaySeconds)
        activitiesPlayed = userDefaults.integer(forKey: Keys.activitiesPlayed)
        perfectStreakFortune = userDefaults.integer(forKey: Keys.perfectStreakFortune)
        bestDuelMargin = userDefaults.integer(forKey: Keys.bestDuelMargin)
        if let data = userDefaults.data(forKey: Keys.fastestPathTurns),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            fastestPathTurnsBest = decoded
        } else {
            fastestPathTurnsBest = [:]
        }

        NotificationCenter.default.publisher(for: .gameProgressDidReset)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.reloadFromDefaults()
                }
            }
            .store(in: &cancellables)
    }

    private func reloadFromDefaults() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        if let data = defaults.data(forKey: Keys.starsMap),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            starsByLevelKey = decoded
        } else {
            starsByLevelKey = [:]
        }
        totalPlaySeconds = defaults.double(forKey: Keys.totalPlaySeconds)
        activitiesPlayed = defaults.integer(forKey: Keys.activitiesPlayed)
        perfectStreakFortune = defaults.integer(forKey: Keys.perfectStreakFortune)
        bestDuelMargin = defaults.integer(forKey: Keys.bestDuelMargin)
        if let data = defaults.data(forKey: Keys.fastestPathTurns),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            fastestPathTurnsBest = decoded
        } else {
            fastestPathTurnsBest = [:]
        }
    }

    func completeOnboarding() {
        defaults.set(true, forKey: Keys.hasSeenOnboarding)
        hasSeenOnboarding = true
    }

    func stars(for address: LevelAddress) -> Int {
        starsByLevelKey[address.storageKey] ?? 0
    }

    func isLevelUnlocked(_ address: LevelAddress) -> Bool {
        guard LevelAddress.validRange.contains(address.levelIndex) else { return false }
        if address.levelIndex == 1 { return true }
        let prev = LevelAddress(activity: address.activity, difficulty: address.difficulty, levelIndex: address.levelIndex - 1)
        return stars(for: prev) >= 1
    }

    func recordSession(
        address: LevelAddress,
        outcome: ActivitySessionOutcome
    ) {
        let key = address.storageKey
        let previous = starsByLevelKey[key] ?? 0
        if outcome.starsEarned > previous {
            starsByLevelKey[key] = outcome.starsEarned
            persistStars()
        }

        totalPlaySeconds += outcome.durationSeconds
        defaults.set(totalPlaySeconds, forKey: Keys.totalPlaySeconds)

        activitiesPlayed += 1
        defaults.set(activitiesPlayed, forKey: Keys.activitiesPlayed)

        if outcome.won {
            updateTrackingMetrics(address: address, outcome: outcome)
        }

        objectWillChange.send()
    }

    private func updateTrackingMetrics(address: LevelAddress, outcome: ActivitySessionOutcome) {
        switch address.activity {
        case .diceDuel:
            let margin = max(0, outcome.score)
            if margin > bestDuelMargin {
                bestDuelMargin = margin
                defaults.set(bestDuelMargin, forKey: Keys.bestDuelMargin)
            }
        case .fortunesRoll:
            perfectStreakFortune = max(perfectStreakFortune, outcome.score)
            defaults.set(perfectStreakFortune, forKey: Keys.perfectStreakFortune)
        case .luckyPath:
            let turns = max(1, outcome.score)
            let pathKey = "\(address.difficulty.rawValue)_\(address.levelIndex)"
            if let existing = fastestPathTurnsBest[pathKey] {
                if turns < existing {
                    fastestPathTurnsBest[pathKey] = turns
                    persistFastestPath()
                }
            } else {
                fastestPathTurnsBest[pathKey] = turns
                persistFastestPath()
            }
        }
    }

    private func persistStars() {
        if let data = try? JSONEncoder().encode(starsByLevelKey) {
            defaults.set(data, forKey: Keys.starsMap)
        }
    }

    private func persistFastestPath() {
        if let data = try? JSONEncoder().encode(fastestPathTurnsBest) {
            defaults.set(data, forKey: Keys.fastestPathTurns)
        }
    }

    func totalStars(for activity: ActivityKind, difficulty: Difficulty) -> Int {
        var sum = 0
        for level in LevelAddress.validRange {
            let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
            sum += stars(for: addr)
        }
        return sum
    }

    func allLevelsCompleted(for activity: ActivityKind, difficulty: Difficulty) -> Bool {
        for level in LevelAddress.validRange {
            let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
            guard stars(for: addr) >= 1 else { return false }
        }
        return true
    }

    func grandTotalStars() -> Int {
        ActivityKind.allCases.reduce(0) { partial, activity in
            partial + Difficulty.allCases.reduce(0) { p, d in
                p + totalStars(for: activity, difficulty: d)
            }
        }
    }

    func clearedStagesCount() -> Int {
        var count = 0
        for activity in ActivityKind.allCases {
            for difficulty in Difficulty.allCases {
                for level in LevelAddress.validRange {
                    let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
                    if stars(for: addr) >= 1 {
                        count += 1
                    }
                }
            }
        }
        return count
    }

    func unlockedAchievementsCount() -> Int {
        achievements().filter(\.unlocked).count
    }

    func totalAchievementsCount() -> Int {
        achievements().count
    }

    /// Next stage worth playing: first unlocked level under three stars (stable activity order).
    func suggestedNextAddress(difficulty: Difficulty) -> LevelAddress? {
        for activity in ActivityKind.allCases {
            for level in LevelAddress.validRange {
                let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
                guard isLevelUnlocked(addr) else { continue }
                if stars(for: addr) < 3 {
                    return addr
                }
            }
        }
        return nil
    }

    private func countThreeStarStages() -> Int {
        starsByLevelKey.values.filter { $0 >= 3 }.count
    }

    private func hasHalfTrackClear() -> Bool {
        for activity in ActivityKind.allCases {
            for difficulty in Difficulty.allCases {
                var segmentOk = true
                for level in 1...9 {
                    let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
                    if stars(for: addr) < 1 {
                        segmentOk = false
                        break
                    }
                }
                if segmentOk { return true }
            }
        }
        return false
    }

    private func hasSummitClear() -> Bool {
        for activity in ActivityKind.allCases {
            for difficulty in Difficulty.allCases {
                let last = LevelAddress(
                    activity: activity,
                    difficulty: difficulty,
                    levelIndex: LevelAddress.levelsPerTrack
                )
                if stars(for: last) >= 1 { return true }
            }
        }
        return false
    }

    private func hasDeepStageClear(minimumLevel: Int) -> Bool {
        for activity in ActivityKind.allCases {
            for difficulty in Difficulty.allCases {
                for level in minimumLevel...LevelAddress.levelsPerTrack {
                    let addr = LevelAddress(activity: activity, difficulty: difficulty, levelIndex: level)
                    if stars(for: addr) >= 1 { return true }
                }
            }
        }
        return false
    }

    struct Achievement: Identifiable, Hashable {
        let id: String
        let title: String
        let detail: String
        let unlocked: Bool
    }

    func achievements() -> [Achievement] {
        let totalStars = grandTotalStars()
        let firstClear = activitiesPlayed >= 1
        let tripleStar = starsByLevelKey.values.contains(3)
        let halfway = hasHalfTrackClear()
        let explorer = ActivityKind.allCases.contains { activity in
            Difficulty.allCases.contains { difficulty in
                allLevelsCompleted(for: activity, difficulty: difficulty)
            }
        }
        let summit = hasSummitClear()
        let deepRun = hasDeepStageClear(minimumLevel: 12)
        let dedicated = activitiesPlayed >= 20
        let marathon = activitiesPlayed >= 50
        let century = activitiesPlayed >= 90
        let starBronze = totalStars >= 45
        let starSilver = totalStars >= 110
        let starGold = totalStars >= 200
        let starDiamond = totalStars >= 320
        let perfectionist = countThreeStarStages() >= 15
        let elitePerfect = countThreeStarStages() >= 35

        return [
            Achievement(
                id: "first_clear",
                title: "First Clear",
                detail: "Finish any stage once.",
                unlocked: firstClear
            ),
            Achievement(
                id: "perfect_round",
                title: "Flawless Round",
                detail: "Earn three stars on any stage.",
                unlocked: tripleStar
            ),
            Achievement(
                id: "halfway_hero",
                title: "Halfway Hero",
                detail: "Clear stages 1–9 on one full track.",
                unlocked: halfway
            ),
            Achievement(
                id: "deep_runner",
                title: "Deep Runner",
                detail: "Reach stage 12 or higher with a clear.",
                unlocked: deepRun
            ),
            Achievement(
                id: "summit_spire",
                title: "Summit Spire",
                detail: "Clear the final stage on any track.",
                unlocked: summit
            ),
            Achievement(
                id: "path_master",
                title: "Trail Expert",
                detail: "Clear every stage in one difficulty track.",
                unlocked: explorer
            ),
            Achievement(
                id: "dedicated_roller",
                title: "Dedicated Roller",
                detail: "Complete twenty stages in total.",
                unlocked: dedicated
            ),
            Achievement(
                id: "marathon_runner",
                title: "Marathon Runner",
                detail: "Complete fifty stages in total.",
                unlocked: marathon
            ),
            Achievement(
                id: "century_club",
                title: "Century Club",
                detail: "Complete ninety stages in total.",
                unlocked: century
            ),
            Achievement(
                id: "star_bronze",
                title: "Bronze Constellation",
                detail: "Collect forty-five stars overall.",
                unlocked: starBronze
            ),
            Achievement(
                id: "star_silver",
                title: "Silver Constellation",
                detail: "Collect one hundred ten stars overall.",
                unlocked: starSilver
            ),
            Achievement(
                id: "star_gold",
                title: "Gold Constellation",
                detail: "Collect two hundred stars overall.",
                unlocked: starGold
            ),
            Achievement(
                id: "star_diamond",
                title: "Diamond Constellation",
                detail: "Collect three hundred twenty stars overall.",
                unlocked: starDiamond
            ),
            Achievement(
                id: "perfection_hunter",
                title: "Perfection Hunter",
                detail: "Earn three stars on fifteen different stages.",
                unlocked: perfectionist
            ),
            Achievement(
                id: "elite_roller",
                title: "Elite Roller",
                detail: "Earn three stars on thirty-five different stages.",
                unlocked: elitePerfect
            )
        ]
    }

    func newlyUnlockedAchievements(comparedTo prior: Set<String>) -> [Achievement] {
        let current = Set(achievements().filter(\.unlocked).map(\.id))
        let fresh = current.subtracting(prior)
        return achievements().filter { fresh.contains($0.id) }
    }

    func resetAllProgress() {
        let keys = [
            Keys.hasSeenOnboarding,
            Keys.starsMap,
            Keys.totalPlaySeconds,
            Keys.activitiesPlayed,
            Keys.perfectStreakFortune,
            Keys.bestDuelMargin,
            Keys.fastestPathTurns
        ]
        keys.forEach { defaults.removeObject(forKey: $0) }
        NotificationCenter.default.post(name: .gameProgressDidReset, object: nil)
    }
}

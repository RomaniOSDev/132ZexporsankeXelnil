//
//  AppRoute.swift
//  132ZexporsankeXelnil
//

import Foundation

enum AppRoute: Hashable {
    case levelBoard(activity: ActivityKind, difficulty: Difficulty)
    case diceDuel(LevelAddress)
    case fortunesRoll(LevelAddress)
    case luckyPath(LevelAddress)
    case wrapUp(address: LevelAddress, outcome: ActivitySessionOutcome, freshAchievements: [String])
}

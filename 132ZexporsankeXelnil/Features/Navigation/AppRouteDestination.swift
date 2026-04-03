//
//  AppRouteDestination.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct AppRouteDestination: View {
    let route: AppRoute
    @Binding var path: NavigationPath

    var body: some View {
        switch route {
        case let .levelBoard(activity, difficulty):
            LevelGridView(activity: activity, difficulty: difficulty, path: $path)
        case let .diceDuel(address):
            DiceDuelView(address: address, path: $path)
        case let .fortunesRoll(address):
            FortunesRollView(address: address, path: $path)
        case let .luckyPath(address):
            LuckyPathView(address: address, path: $path)
        case let .wrapUp(address, outcome, fresh):
            ActivityResultView(address: address, outcome: outcome, freshAchievementIDs: fresh, path: $path)
        }
    }
}

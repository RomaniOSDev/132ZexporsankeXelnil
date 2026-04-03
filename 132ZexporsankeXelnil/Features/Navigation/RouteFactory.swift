//
//  RouteFactory.swift
//  132ZexporsankeXelnil
//

import Foundation

enum RouteFactory {
    static func activityRoute(for address: LevelAddress) -> AppRoute {
        switch address.activity {
        case .diceDuel:
            return .diceDuel(address)
        case .fortunesRoll:
            return .fortunesRoll(address)
        case .luckyPath:
            return .luckyPath(address)
        }
    }
}

//
//  ChallengesNavigationShell.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct ChallengesNavigationShell: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ChallengesRootView(path: $path)
                .navigationDestination(for: AppRoute.self) { route in
                    AppRouteDestination(route: route, path: $path)
                }
        }
        .onReceive(NotificationCenter.default.publisher(for: .gameProgressDidReset)) { _ in
            path = NavigationPath()
        }
    }
}

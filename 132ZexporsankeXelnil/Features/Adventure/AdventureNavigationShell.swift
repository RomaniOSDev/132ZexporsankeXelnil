//
//  AdventureNavigationShell.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct AdventureNavigationShell: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            AdventureRootView(path: $path)
                .navigationDestination(for: AppRoute.self) { route in
                    AppRouteDestination(route: route, path: $path)
                }
        }
        .onReceive(NotificationCenter.default.publisher(for: .gameProgressDidReset)) { _ in
            path = NavigationPath()
        }
    }
}

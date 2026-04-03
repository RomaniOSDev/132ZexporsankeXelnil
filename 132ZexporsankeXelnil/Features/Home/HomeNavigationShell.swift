//
//  HomeNavigationShell.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct HomeNavigationShell: View {
    @Binding var selectedTab: Int
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(path: $path, selectedTab: $selectedTab)
                .navigationDestination(for: AppRoute.self) { route in
                    AppRouteDestination(route: route, path: $path)
                }
        }
        .onReceive(NotificationCenter.default.publisher(for: .gameProgressDidReset)) { _ in
            path = NavigationPath()
        }
    }
}

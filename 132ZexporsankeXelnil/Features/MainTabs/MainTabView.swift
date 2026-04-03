//
//  MainTabView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct MainTabView: View {
    @State private var tab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            AppScreenBackgroundView()

            Group {
                switch tab {
                case 0:
                    HomeNavigationShell(selectedTab: $tab)
                case 1:
                    AdventureNavigationShell()
                case 2:
                    ChallengesNavigationShell()
                case 3:
                    NavigationStack {
                        ProfileView()
                    }
                default:
                    HomeNavigationShell(selectedTab: $tab)
                }
            }
            .padding(.bottom, 78)

            CustomTabBar(selection: $tab)
        }
    }
}

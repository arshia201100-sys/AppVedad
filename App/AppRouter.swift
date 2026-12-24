//
//  AppRouter.swift
//  VedadTeamApp
//
//  Coordinator / Router for navigation using NavigationStack.
//

import SwiftUI

enum AppRoute: Hashable {
    case splash
    case teamCodeLogin
    case profileSetup
    case requestSent
    case lobby
    case team
    case chat
    case userProfile
    case settings
}

@MainActor
final class AppRouter: ObservableObject {
    @Published private(set) var path: [AppRoute] = []
    @Published private(set) var presentedSheet: AppRoute?

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }

    func present(_ route: AppRoute) {
        presentedSheet = route
    }

    func dismiss() {
        presentedSheet = nil
    }
}

//
//  VedadTeamAppApp.swift
//  VedadTeamApp
//

import SwiftUI

@main
struct VedadTeamAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var router = AppRouter()
    @StateObject private var authViewModel = AuthViewModel(networkService: APIClient(baseURL: APIConfig.baseURL))
    @StateObject private var locale = LocaleViewModel.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(router)
                .environmentObject(authViewModel)
                .environmentObject(locale)
                .environment(\.locale, locale.locale)
                .environment(\.layoutDirection, locale.layoutDirection)
                .preferredColorScheme(authViewModel.colorScheme)
                .task {
                    authViewModel.restoreSession()
                    _ = await NotificationManager.shared.requestAuthorization()
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var authViewModel: AuthViewModel
    @EnvironmentObject private var locale: LocaleViewModel

    private var pathBinding: Binding<[AppRoute]> {
        Binding(
            get: { router.path },
            set: { router.path = $0 }
        )
    }

    var body: some View {
        NavigationStack(path: pathBinding) {
            initialView
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private var initialView: some View {
        switch authViewModel.screen {
        case .splash:
            SplashView()
        case .teamCodeLogin:
            TeamCodeLoginView()
        case .profileSetup:
            ProfileSetupView()
        case .requestSent:
            RequestSentView()
        case .lobby:
            LobbyView()
        case .team:
            TeamView()
        case .chat:
            AdminChatView()
        case .userProfile:
            UserProfileView()
        case .settings:
            SettingsView()
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .splash:
            SplashView()
        case .teamCodeLogin:
            TeamCodeLoginView()
        case .profileSetup:
            ProfileSetupView()
        case .requestSent:
            RequestSentView()
        case .lobby:
            LobbyView()
        case .team:
            TeamView()
        case .chat:
            AdminChatView()
        case .userProfile:
            UserProfileView()
        case .settings:
            SettingsView()
        }
    }
}

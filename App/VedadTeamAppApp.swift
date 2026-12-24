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
                    // Push notifications: permission + device-token registration (scaffolded;
                    // APNs delivery requires Apple Developer account — see NotificationManager.swift)
                    _ = await NotificationManager.shared.requestAuthorization()
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var authViewModel: AuthViewModel
    @EnvironmentObject private var locale: LocaleViewModel

    var body: some View {
        NavigationStack(path: $router.path) {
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
            SplashView(viewModel: authViewModel)
        case .teamCodeLogin:
            TeamCodeLoginView(viewModel: authViewModel)
        case .profileSetup:
            ProfileSetupView(viewModel: authViewModel)
        case .requestSent:
            RequestSentView(viewModel: authViewModel)
        case .lobby:
            LobbyView(viewModel: authViewModel)
        case .team:
            TeamView(viewModel: authViewModel)
        case .chat:
            AdminChatView(viewModel: authViewModel)
        case .userProfile:
            UserProfileView(viewModel: authViewModel)
        case .settings:
            SettingsView(viewModel: authViewModel, locale: locale)
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .splash:
            SplashView(viewModel: authViewModel)
        case .teamCodeLogin:
            TeamCodeLoginView(viewModel: authViewModel)
        case .profileSetup:
            ProfileSetupView(viewModel: authViewModel)
        case .requestSent:
            RequestSentView(viewModel: authViewModel)
        case .lobby:
            LobbyView(viewModel: authViewModel)
        case .team:
            TeamView(viewModel: authViewModel)
        case .chat:
            AdminChatView(viewModel: authViewModel)
        case .userProfile:
            UserProfileView(viewModel: authViewModel)
        case .settings:
            SettingsView(viewModel: authViewModel, locale: locale)
        }
    }
}

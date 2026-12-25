//
//  VedadTeamAppApp.swift
//  VedadTeamApp
//

import SwiftUI

@main
struct VedadTeamAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    @StateObject private var authViewModel: AuthViewModel
    @StateObject private var router: AppRouter
    @StateObject private var locale: LocaleViewModel

    init() {
        let router = AppRouter()
        let locale = LocaleViewModel.shared
        let client = APIClient(baseURL: APIConfig.baseURL)
        _router = StateObject(wrappedValue: router)
        _locale = StateObject(wrappedValue: locale)
        _authViewModel = StateObject(
            wrappedValue: AuthViewModel(networkService: client, router: router, locale: locale)
        )
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                switch authViewModel.screen {
                case .teamCodeLogin:
                    LoginHubView()
                        .environmentObject(authViewModel)
                case .profileSetup:
                    ProfileSetupView()
                        .environmentObject(authViewModel)
                case .requestSent:
                    RequestSentView()
                        .environmentObject(authViewModel)
                case .lobby:
                    LobbyView()
                        .environmentObject(authViewModel)
                case .team:
                    TeamView()
                        .environmentObject(authViewModel)
                case .chat:
                    AdminChatView()
                        .environmentObject(authViewModel)
                case .userProfile:
                    UserProfileView()
                        .environmentObject(authViewModel)
                case .settings:
                    SettingsView()
                        .environmentObject(authViewModel)
                }
            }
            .environmentObject(router)
            .environmentObject(locale)
            .environment(\.layoutDirection, locale.layoutDirection)
            .preferredColorScheme(authViewModel.colorScheme ?? .dark)
            .onAppear {
                authViewModel.restoreSession()
            }
        }
    }
}

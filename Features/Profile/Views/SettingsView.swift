//
//  SettingsView.swift
//  VedadTeamApp
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var notificationsEnabled = true
    @State private var profileColor = "#00E5FF"
    @State private var selectedLanguage = "fa"

    var body: some View {
        ZStack {
            LiquidGlassBackdrop()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    HStack {
                        Button {
                            viewModel.screen = .lobby
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .liquidGlass(cornerRadius: 12, kind: .interactive)
                        }
                        Spacer()
                        Text("Settings").font(.headline.bold()).foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 64, height: 32)
                    }

                    VStack(spacing: 14) {
                        Toggle("Notifications", isOn: $notificationsEnabled)
                            .foregroundColor(.white)

                        Toggle("Dark Mode", isOn: Binding(
                            get: { viewModel.isDarkMode },
                            set: { _ in viewModel.toggleDarkMode() }
                        ))
                        .foregroundColor(.white)

                        Button {
                            Task {
                                await viewModel.saveSettings(
                                    notifications: notificationsEnabled,
                                    profileColor: profileColor,
                                    darkMode: viewModel.isDarkMode,
                                    language: selectedLanguage
                                )
                            }
                        } label: {
                            Text("Save Settings")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.cyan.opacity(0.9))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        Button(role: .destructive) {
                            viewModel.logout()
                        } label: {
                            Text("Logout")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .liquidGlass(cornerRadius: 14, kind: .clear, tint: .red)
                                .foregroundColor(.red)
                        }
                    }
                    .padding(18)
                    .liquidGlass(cornerRadius: 22, kind: .regular, tint: .cyan)
                }
                .padding(18)
            }
        }
        .preferredColorScheme(.dark)
    }
}

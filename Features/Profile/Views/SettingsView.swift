//
//  SettingsView.swift
//  VedadTeamApp
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var notificationsEnabled = true
    @State private var profileColor = "#2890FF"
    @State private var selectedLanguage = "fa"
    @State private var savedText: String?

    private var isDark: Bool { viewModel.isDarkMode }
    private let blueTick = Color(red: 0.16, green: 0.56, blue: 1.0)

    var body: some View {
        ZStack {
            LiquidGlassBackdrop(isDark: isDark)

            ScrollView(showsIndicators: false) {
                NativeGlassContainer(spacing: 16) {
                    VStack(spacing: 16) {
                        HStack {
                            Button { viewModel.screen = .lobby } label: {
                                HStack(spacing: 6) { Image(systemName: "chevron.left"); Text("Back") }
                                    .font(.subheadline.weight(.semibold)).foregroundColor(.primary)
                                    .padding(.horizontal, 14).padding(.vertical, 9)
                                    .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                            Text("Settings").font(.headline.bold()).foregroundColor(.primary)
                            Spacer()
                            Color.clear.frame(width: 72, height: 32)
                        }

                        VStack(spacing: 14) {
                            Toggle("Notifications", isOn: $notificationsEnabled).foregroundColor(.primary)
                            Toggle("Dark Mode", isOn: Binding(
                                get: { viewModel.isDarkMode },
                                set: { newValue in if viewModel.isDarkMode != newValue { viewModel.toggleDarkMode() } }
                            )).foregroundColor(.primary)

                            if let savedText {
                                Text(savedText).font(.caption.monospaced()).foregroundColor(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                            }

                            Button {
                                Task { @MainActor in
                                    await viewModel.saveSettings(
                                        notifications: notificationsEnabled,
                                        profileColor: profileColor,
                                        darkMode: viewModel.isDarkMode,
                                        language: selectedLanguage
                                    )
                                    if viewModel.errorMessage == nil { savedText = "Settings saved" }
                                }
                            } label: {
                                Text("Save Settings").font(.headline.bold()).frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(Capsule().fill(isDark ? Color.white : Color.black))
                                    .foregroundColor(isDark ? .black : .white)
                            }
                            .buttonStyle(.plain)

                            Button(role: .destructive) { viewModel.logout() } label: {
                                Text("Logout").font(.headline.bold()).frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .liquidGlass(cornerRadius: 999, kind: .clear, isDark: isDark)
                                    .foregroundColor(.primary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(18).liquidGlass(cornerRadius: 24, kind: .regular, isDark: isDark)

                        if viewModel.isCurrentUserAdmin {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Join Requests (\(viewModel.pendingRequests.count))")
                                        .font(.headline.bold()).foregroundColor(.primary)
                                    Spacer()
                                    Button("Refresh") {
                                        Task { @MainActor in await viewModel.fetchPendingRequests() }
                                    }
                                    .font(.caption.bold()).foregroundColor(blueTick)
                                }

                                if viewModel.pendingRequests.isEmpty {
                                    Text("No pending requests.").font(.caption).foregroundColor(.secondary)
                                } else {
                                    ForEach(viewModel.pendingRequests) { reqUser in
                                        let reqId = reqUser.id
                                        HStack(spacing: 10) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(reqUser.displayName).font(.subheadline.weight(.semibold)).foregroundColor(.primary)
                                                Text("@\(reqUser.username)").font(.caption).foregroundColor(.secondary)
                                            }
                                            Spacer()
                                            Button("Approve") {
                                                Task { @MainActor in await viewModel.approveRequest(userId: reqId) }
                                            }
                                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(Capsule().fill(blueTick))
                                            .foregroundColor(.white)

                                            Button("Reject") {
                                                Task { @MainActor in await viewModel.rejectRequest(userId: reqId) }
                                            }
                                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                                            .liquidGlass(cornerRadius: 999, kind: .clear, isDark: isDark)
                                            .foregroundColor(.primary)
                                        }
                                    }
                                }
                            }
                            .padding(18).liquidGlass(cornerRadius: 24, kind: .regular, isDark: isDark)

                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Banned Members (\(viewModel.bannedMembers.count))")
                                        .font(.headline.bold()).foregroundColor(.primary)
                                    Spacer()
                                    Button("Refresh") {
                                        Task { @MainActor in await viewModel.fetchBannedMembers() }
                                    }
                                    .font(.caption.bold()).foregroundColor(blueTick)
                                }

                                if viewModel.bannedMembers.isEmpty {
                                    Text("No banned members.").font(.caption).foregroundColor(.secondary)
                                } else {
                                    ForEach(viewModel.bannedMembers) { bannedUser in
                                        let uid = bannedUser.id
                                        HStack(spacing: 10) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(bannedUser.displayName).font(.subheadline.weight(.semibold)).foregroundColor(.primary)
                                                Text("@\(bannedUser.username)").font(.caption).foregroundColor(.secondary)
                                            }
                                            Spacer()
                                            Button("Unban") {
                                                Task { @MainActor in
                                                    await viewModel.unbanUser(uid)
                                                    await viewModel.fetchBannedMembers()
                                                }
                                            }
                                            .font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(Capsule().fill(isDark ? Color.white : Color.black))
                                            .foregroundColor(isDark ? .black : .white)
                                        }
                                    }
                                }
                            }
                            .padding(18).liquidGlass(cornerRadius: 24, kind: .regular, isDark: isDark)
                        }
                    }
                }
                .padding(18)
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
        .task {
            if viewModel.isCurrentUserAdmin {
                await viewModel.fetchPendingRequests()
                await viewModel.fetchBannedMembers()
            }
        }
    }
}

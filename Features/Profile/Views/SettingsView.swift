//
//  SettingsView.swift
//  VedadTeamApp
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @EnvironmentObject var locale: LocaleViewModel
    @State private var notifications: Bool = true
    @State private var profileColorHex: String = "#0088cc"

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            List {
                Section(header: Text(L10n.notifications)) {
                    Toggle(L10n.sendNotifications, isOn: $notifications)
                        .onChange(of: notifications) { _ in Task { await save() } }
                    Toggle(L10n.adminAnnouncements, isOn: .constant(true))
                }

                Section(header: Text(L10n.profileAppearance)) {
                    ColorPicker(L10n.profileColor, selection: Binding(
                        get: { Color(hex: profileColorHex) },
                        set: { newColor in
                            profileColorHex = newColor.toHexString()
                            Task { await save() }
                        }
                    ))
                }

                Section(header: Text(L10n.appearanceMode)) {
                    Picker(L10n.appearanceMode, selection: Binding(
                        get: { viewModel.isDarkMode ? 1 : 0 },
                        set: { newValue in
                            viewModel.isDarkMode = (newValue == 1)
                            Task { await save() }
                        }
                    )) {
                        Text(L10n.lightMode).tag(0)
                        Text(L10n.darkMode).tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section(header: Text(L10n.appLanguage)) {
                    LanguagePickerRow(locale: locale)
                }

                Section(header: Text(L10n.verifiedTick)) {
                    if let user = viewModel.currentUser, user.isVerified {
                        HStack {
                            Text(L10n.verifiedTickActive)
                            Spacer()
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(Color.brandPrimary)
                        }
                    } else if let user = viewModel.currentUser,
                              (user.role == .admin || user.role == .superAdmin) {
                        Text(L10n.verifiedTickAdminDesc)
                            .font(Font.Vedad.subheadline).foregroundColor(.secondary)
                    } else {
                        Button(L10n.requestVerifiedTick) {
                            Task { await viewModel.requestVerifiedTick() }
                        }
                        .font(Font.Vedad.subheadline).fontWeight(.semibold)
                        .foregroundColor(Color.brandPrimary)
                    }
                }

                Section(header: Text(L10n.premiumReward)) {
                    if let user = viewModel.currentUser {
                        HStack {
                            Text(L10n.premiumStatus)
                            Spacer()
                            Text(user.isPremium ? L10n.premiumActive : L10n.premiumInactive)
                                .foregroundColor(user.isPremium ? Color.premiumGold : .secondary)
                                .fontWeight(.semibold)
                        }
                        if user.role == .superAdmin {
                            ForEach(viewModel.members.filter { $0.role != .superAdmin }) { member in
                                HStack {
                                    Text(member.displayName)
                                    Spacer()
                                    Button(member.isPremium ? L10n.premiumDisable : L10n.premiumEnable) {
                                        Task { await viewModel.togglePremium(for: member.id) }
                                    }
                                    .font(.caption)
                                    .foregroundColor(member.isPremium ? .secondary : Color.brandPrimary)
                                }
                            }
                        }
                    }
                }

                Section(header: Text(L10n.adminManagement)) {
                    if let user = viewModel.currentUser, user.role == .superAdmin {
                        ForEach(viewModel.members.filter { $0.role == .member }) { member in
                            HStack {
                                Text(member.displayName)
                                Spacer()
                                Button(L10n.makeAdmin) {
                                    Task { await viewModel.makeAdmin(member.id) }
                                }
                                .font(.caption).foregroundColor(Color.brandPrimary)
                            }
                        }
                        ForEach(viewModel.members.filter { $0.role == .admin }) { admin in
                            HStack {
                                Text(admin.displayName)
                                Spacer()
                                Button(L10n.deAdmin) {
                                    Task { await viewModel.removeAdmin(admin.id) }
                                }
                                .font(.caption).foregroundColor(.error)
                            }
                        }
                    } else {
                        Text(L10n.adminManagementOwner)
                            .font(Font.Vedad.subheadline).foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle(L10n.settings)
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.fetchSettings()
                notifications = true
                profileColorHex = "#0088cc"
            }
        }
    }

    private func save() async {
        await viewModel.saveSettings(
            notifications: notifications,
            profileColor: profileColorHex,
            darkMode: viewModel.isDarkMode,
            language: locale.language.rawValue
        )
    }
}

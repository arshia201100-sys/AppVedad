//
//  UserProfileView.swift
//  VedadTeamApp
//

import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""

    var body: some View {
        Group {
            if let user = viewModel.currentUser {
                profileContent(user: user)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(L10n.myProfile)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func profileContent(user: User) -> some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            ScrollView {
                VStack(spacing: VedadSpacing.lg) {
                    if let urlString = user.profileImageURL, let url = URL(string: urlString) {
                        AsyncImage(url: url) { image in image.resizable() } placeholder: {
                            Color.secondaryBackground
                        }
                        .frame(width: 110, height: 110)
                        .clipShape(Circle())
                    } else {
                        Circle().fill(Color.brandPrimary.opacity(0.2)).frame(width: 110, height: 110)
                            .overlay(
                                Text(String(user.displayName.prefix(1)))
                                    .font(.title.weight(.bold))
                                    .foregroundColor(.brandPrimary)
                            )
                    }
                    Button(L10n.changeProfilePhoto) { /* image picker */ }
                        .font(Font.Vedad.caption2)
                        .foregroundColor(Color.brandPrimary)

                    VStack(spacing: VedadSpacing.xs) {
                        Text(user.displayName).font(Font.Vedad.title2).fontWeight(.bold)
                        Text("@\(user.username)").font(Font.Vedad.subheadline).foregroundColor(.secondary)
                        if user.isPremium { PremiumBadge() }
                        if let rank = user.rank {
                            RankBadge(rank: rank, colorHex: user.rankColorHex)
                        }
                    }

                    VStack(alignment: .leading, spacing: VedadSpacing.xs) {
                        Text(L10n.bioLabel).font(Font.Vedad.headline)
                        Text(user.bio.isEmpty ? L10n.noBio : user.bio)
                            .font(Font.Vedad.body)
                            .foregroundColor(user.bio.isEmpty ? .secondary : .primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(VedadSpacing.md)
                    .background(Color.secondaryBackground)
                    .cornerRadius(VedadRadius.md)

                    SectionHeader(title: L10n.membersList)
                    if viewModel.members.isEmpty {
                        EmptyState(icon: "person.2.slash", title: languageEmptyState, subtitle: "")
                    } else {
                        ForEach(viewModel.members) { member in
                            MemberRow(member: member, viewModel: viewModel)
                        }
                    }

                    VStack(alignment: .leading, spacing: VedadSpacing.sm) {
                        Text(L10n.setPassword).font(Font.Vedad.headline)
                        if let user = viewModel.currentUser, user.isVerified {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundColor(Color.brandPrimary)
                                Text(L10n.verifiedTickActive).font(Font.Vedad.caption2).foregroundColor(.secondary)
                            }
                        }
                        SecureField(L10n.currentPasswordPlaceholder, text: $currentPassword)
                            .textFieldStyle(.roundedBorder)
                        SecureField(L10n.newPasswordPlaceholder, text: $newPassword)
                            .textFieldStyle(.roundedBorder)
                        Button(L10n.savePassword) {
                            Task {
                                await viewModel.changePassword(currentPassword: currentPassword, newPassword: newPassword)
                                if viewModel.errorMessage == nil {
                                    currentPassword = ""
                                    newPassword = ""
                                }
                            }
                        }
                        .font(Font.Vedad.subheadline).fontWeight(.semibold)
                        .foregroundColor(Color.brandPrimary)
                    }
                    .padding(VedadSpacing.md)
                    .background(Color.secondaryBackground)
                    .cornerRadius(VedadRadius.md)
                }
                .padding(.horizontal, VedadSpacing.md)
                .padding(.vertical)
            }
        }
    }

    private var languageEmptyState: String {
        LocaleViewModel.shared.language == .persian ? "اعضایی نیست" : "No members"
    }
}

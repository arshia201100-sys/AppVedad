//
//  LobbyView.swift
//  VedadTeamApp
//

import SwiftUI

struct LobbyView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    var body: some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            ScrollView {
                VStack(spacing: VedadSpacing.lg) {
                    Text(L10n.lobby)
                        .font(Font.Vedad.title2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, VedadSpacing.md)

                    VStack(spacing: VedadSpacing.md) {
                        LobbyLink(icon: "paperplane.fill", title: L10n.telegramChannel, subtitle: L10n.telegramChannelLink, color: .brandPrimary)
                        LobbyLink(icon: "link.circle.fill", title: L10n.daxLink, subtitle: L10n.daxLinkUrl, color: .brandPrimaryDark)
                        LobbyLink(icon: "person.crop.circle.badge.checkmark", title: L10n.telegramAdmin, subtitle: L10n.telegramAdminLink, color: .brandAccent)
                        LobbyLink(icon: "tree.fill", title: L10n.christmasMotion, subtitle: L10n.teamVedad, color: .rankGreen)
                    }
                    .padding(.horizontal, VedadSpacing.md)

                    if let team = viewModel.currentTeam {
                        VStack(alignment: .leading, spacing: VedadSpacing.xs) {
                            HStack {
                                Text(team.name).font(Font.Vedad.headline).fontWeight(.bold)
                                Spacer()
                                Text("\(team.memberIds.count) \(L10n.membersCountLabel)").font(Font.Vedad.caption2).foregroundColor(.secondary)
                            }
                            Text(team.bio).font(Font.Vedad.caption2).foregroundColor(.secondary)
                        }
                        .padding(VedadSpacing.md)
                        .background(Color.secondaryBackground)
                        .cornerRadius(VedadRadius.lg)
                        .padding(.horizontal, VedadSpacing.md)
                    }

                    Button {
                        withAnimation { viewModel.screen = .team }
                    } label: {
                        GlassButton(title: L10n.enterTeam, icon: "door.right.hand.open") {}
                    }
                }
                .padding(.vertical)
            }
        }
    }
}

struct LobbyLink: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack(spacing: VedadSpacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: VedadSpacing.xs) {
                Text(title).font(Font.Vedad.subheadline).fontWeight(.semibold).foregroundColor(.primary)
                Text(subtitle).font(Font.Vedad.caption2).foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(Font.Vedad.caption2).foregroundStyle(.tertiary)
        }
        .padding(VedadSpacing.md)
        .background(Color.secondaryBackground)
        .cornerRadius(VedadRadius.md)
    }
}

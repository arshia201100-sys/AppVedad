//
//  TeamView.swift
//  VedadTeamApp
//

import SwiftUI

struct TeamView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    // Rank-assignment sheet (admin / super-admin only)
    @State private var rankMember: User?
    @State private var rankTitle: String = ""
    @State private var rankColorHex: String = "#0088cc"
    @State private var showingRankSheet = false

    var body: some View {
        Group {
            if let team = viewModel.currentTeam {
                teamContent(team: team)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(viewModel.currentTeam?.name ?? L10n.teamVedad)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { viewModel.screen = .userProfile } label: {
                    Image(systemName: "person.crop.circle")
                }
            }
        }
        .sheet(isPresented: $showingRankSheet) {
            NavigationStack {
                ZStack {
                    Color.elevatedSurface.ignoresSafeArea()

                    VStack(spacing: VedadSpacing.lg) {
                        if let member = rankMember {
                            Text(member.displayName).font(Font.Vedad.title2).fontWeight(.bold)
                            Text("@\(member.username)").font(Font.Vedad.subheadline).foregroundColor(.secondary)

                            VStack(alignment: .leading, spacing: VedadSpacing.md) {
                                TextField(L10n.setRankTitle, text: $rankTitle)
                                    .textFieldStyle(.roundedBorder)
                                TextField(L10n.setRankColor, text: $rankColorHex)
                                    .textFieldStyle(.roundedBorder)
                            }
                            .padding(.horizontal, VedadSpacing.lg)

                            GlassButton(title: L10n.setRankButton, icon: "star.fill") {
                                guard let member = rankMember, !rankTitle.isEmpty else { return }
                                Task {
                                    await viewModel.setRank(for: member.id, title: rankTitle, colorHex: rankColorHex)
                                    closeRankSheet()
                                }
                            }
                            .disabled(rankTitle.isEmpty)
                        }
                    }
                    .padding(.vertical)
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(L10n.cancel) { closeRankSheet() }
                    }
                }
            }
        }
    }

    private func closeRankSheet() {
        showingRankSheet = false
        rankMember = nil
        rankTitle = ""
        rankColorHex = "#0088cc"
    }

    @ViewBuilder
    private func teamContent(team: Team) -> some View {
        ZStack {
            Color.elevatedSurface.ignoresSafeArea()

            ScrollView {
                VStack(spacing: VedadSpacing.lg) {
                    VStack(spacing: VedadSpacing.md) {
                        if let urlString = team.profileImageURL, let url = URL(string: urlString) {
                            AsyncImage(url: url) { image in image.resizable() } placeholder: {
                                Color.secondaryBackground
                            }
                            .frame(width: 88, height: 88)
                            .clipShape(Circle())
                        } else {
                            Circle().fill(Color.brandPrimary.opacity(0.2)).frame(width: 88, height: 88)
                                .overlay(Text(String(team.name.prefix(1))).font(.title2.fontWeight(.bold)).foregroundColor(.brandPrimary))
                        }
                        Text(team.name).font(Font.Vedad.title2).fontWeight(.bold)
                        Text(team.bio).font(Font.Vedad.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
                    }
                    .padding()
                    .glassCard(cornerRadius: VedadRadius.xl)
                    .padding(.horizontal, VedadSpacing.md)

                    SectionHeader(title: L10n.announcementsAdmin)
                    if viewModel.announcements.isEmpty {
                        EmptyState(icon: "bell.slash", title: L10n.noAnnouncements, subtitle: L10n.noAnnouncementsDesc)
                    } else {
                        if viewModel.isCurrentUserAdmin {
                            ForEach(viewModel.announcements) { ann in
                                AnnouncementRow(announcement: ann)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            Task {
                                                await viewModel.deleteAnnouncement(ann.id)
                                            }
                                        } label: {
                                            Text(L10n.deleteAnnouncement)
                                        }
                                    }
                            }
                        } else {
                            ForEach(viewModel.announcements) { ann in
                                AnnouncementRow(announcement: ann)
                            }
                        }
                    }

                    SectionHeader(title: L10n.membersRanks)
                    if viewModel.ranks.isEmpty {
                        EmptyState(icon: "star.slash", title: L10n.noRanksSet, subtitle: L10n.noRanksDesc)
                    } else {
                        ForEach(viewModel.ranks) { rank in
                            RankRow(rank: rank)
                        }
                    }

                    SectionHeader(title: "\(L10n.membersList) (\(viewModel.members.count))")
                    ForEach(viewModel.members) { member in
                        MemberRow(
                            member: member,
                            viewModel: viewModel,
                            onBanUnban: viewModel.isCurrentUserAdmin && member.id != viewModel.currentUser?.id ? {
                                Task {
                                    if member.isBanned {
                                        await viewModel.unbanUser(member.id)
                                    } else {
                                        await viewModel.banUser(member.id)
                                    }
                                }
                            } : nil,
                            onSetRank: viewModel.isCurrentUserAdmin ? {
                                rankMember = member
                                rankTitle = member.rank ?? ""
                                rankColorHex = member.rankColorHex ?? "#0088cc"
                                showingRankSheet = true
                            } : nil
                        )
                    }
                }
                .padding(.vertical)
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack {
            Text(title).font(Font.Vedad.headline).fontWeight(.semibold)
            Spacer()
        }
        .padding(.horizontal, VedadSpacing.md)
        .padding(.top, VedadSpacing.sm)
    }
}

struct EmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        VStack(spacing: VedadSpacing.md) {
            Image(systemName: icon).font(.system(size: 40)).foregroundStyle(.tertiary)
            Text(title).font(Font.Vedad.subheadline).fontWeight(.medium)
            Text(subtitle).font(Font.Vedad.caption2).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .padding(VedadSpacing.lg)
        .frame(maxWidth: .infinity)
        .background(Color.secondaryBackground)
        .cornerRadius(VedadRadius.lg)
        .padding(.horizontal, VedadSpacing.md)
    }
}

struct AnnouncementRow: View {
    let announcement: Announcement
    var body: some View {
        VStack(alignment: .leading, spacing: VedadSpacing.xs) {
            Text(announcement.title).font(Font.Vedad.subheadline).fontWeight(.semibold)
            Text(announcement.message).font(Font.Vedad.body).foregroundColor(.primary)
            HStack {
                Text(announcement.postedBy).font(Font.Vedad.caption2).foregroundColor(.secondary)
                Spacer()
                Text(announcement.createdAt.formatted(.dateTime.hour().minute())).font(Font.Vedad.caption2).foregroundStyle(.tertiary)
            }
        }
        .padding(VedadSpacing.md)
        .background(Color.secondaryBackground)
        .cornerRadius(VedadRadius.md)
        .padding(.horizontal, VedadSpacing.md)
    }
}

struct RankRow: View {
    let rank: Rank
    var body: some View {
        HStack(spacing: VedadSpacing.md) {
            RankBadge(rank: rank.title, colorHex: rank.colorHex)
            Text(rank.title).font(Font.Vedad.subheadline).fontWeight(.medium)
            Spacer()
            Image(systemName: "chevron.right").font(Font.Vedad.caption2).foregroundStyle(.tertiary)
        }
        .padding(VedadSpacing.md)
        .background(Color.secondaryBackground)
        .cornerRadius(VedadRadius.md)
        .padding(.horizontal, VedadSpacing.md)
    }
}

struct MemberRow: View {
    let member: User
    @EnvironmentObject var viewModel: AuthViewModel
    var onBanUnban: (() -> Void)?
    var onSetRank: (() -> Void)?
    var body: some View {
        HStack(spacing: VedadSpacing.md) {
            Circle().fill(Color.secondaryBackground).frame(width: 44, height: 44)
                .overlay(Text(String(member.displayName.prefix(1))).font(.headline).foregroundColor(.brandPrimary))
            VStack(alignment: .leading, spacing: VedadSpacing.xs) {
                HStack(spacing: VedadSpacing.xs) {
                    Text(member.displayName).font(Font.Vedad.subheadline).fontWeight(.semibold)
                    if member.isPremium { PremiumBadge() }
                    if member.isBanned { Text(L10n.bannedLabel).font(Font.Vedad.caption2).fontWeight(.bold).foregroundColor(.error) }
                }
                if let rank = member.rank {
                    RankBadge(rank: rank, colorHex: member.rankColorHex)
                }
            }
            Spacer()
            if let onBanUnban {
                Button(member.isBanned ? L10n.unbanLabel : L10n.banLabel) {
                    onBanUnban()
                }
                .font(Font.Vedad.caption2).fontWeight(.semibold)
                .foregroundColor(member.isBanned ? Color.brandPrimary : Color.error)
            }
            if let onSetRank {
                Button(L10n.setRank) {
                    onSetRank()
                }
                .font(Font.Vedad.caption2).fontWeight(.semibold)
                .foregroundColor(Color.brandPrimary)
            }
        }
        .padding(VedadSpacing.md)
        .background(Color.secondaryBackground)
        .cornerRadius(VedadRadius.md)
        .padding(.horizontal, VedadSpacing.md)
        .opacity(member.isBanned ? 0.5 : 1)
    }
}

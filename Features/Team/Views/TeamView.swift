//
//  TeamView.swift
//  VedadTeamApp
//

import SwiftUI

private enum TeamTab: String, CaseIterable {
    case members = "Members"
    case announcements = "Notices"
    case chat = "Chat"

    var icon: String {
        switch self {
        case .members: return "person.2.fill"
        case .announcements: return "megaphone.fill"
        case .chat: return "bubble.left.and.bubble.right.fill"
        }
    }
}

private enum TelegramPalette {
    static func background(isDark: Bool) -> Color {
        isDark ? Color(red: 0.06, green: 0.08, blue: 0.11) : Color(red: 0.94, green: 0.95, blue: 0.97)
    }

    static func card(isDark: Bool) -> Color {
        isDark ? Color(red: 0.12, green: 0.15, blue: 0.20) : Color.white
    }

    static func pillGlass(isDark: Bool) -> Color {
        isDark ? Color.white.opacity(0.09) : Color.white.opacity(0.88)
    }

    static func accent(isDark: Bool) -> Color {
        isDark ? Color(red: 0.35, green: 0.68, blue: 0.98) : Color(red: 0.00, green: 0.48, blue: 0.88)
    }

    static func outgoingBubble(isDark: Bool) -> Color {
        isDark ? Color(red: 0.16, green: 0.31, blue: 0.46) : Color(red: 0.85, green: 0.94, blue: 1.00)
    }
}

struct TeamView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var selectedTab: TeamTab = .members

    // Rank sheet
    @State private var rankMember: User?
    @State private var rankTitle: String = ""
    @State private var rankColorHex: String = "#0088CC"
    @State private var showingRankSheet = false

    // Team info & announcements
    @State private var showingTeamInfoSheet = false
    @State private var showingAnnouncementSheet = false
    @State private var announcementTitle = ""
    @State private var announcementMessage = ""

    // Broadcast chat state
    @State private var chatDraft = ""
    @State private var isMutedBroadcast = false

    private var isDark: Bool { viewModel.isDarkMode }

    var body: some View {
        let team = viewModel.currentTeam ?? Team(
            id: viewModel.resolvedTeamId() ?? "team",
            name: L10n.teamVedad,
            bio: "Beat Team",
            profileImageURL: nil,
            inviteCode: "org12-ZXVedadx",
            ownerId: "",
            adminIds: [],
            memberIds: [],
            announcement: nil
        )

        NavigationStack {
            ZStack {
                TelegramPalette.background(isDark: isDark)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    if selectedTab == .chat {
                        telegramBroadcastTopBar(team: team)
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                    } else {
                        teamHeaderCard(team: team)
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                    }

                    telegramFloatingDock
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)

                    switch selectedTab {
                    case .members:
                        membersTabContent(team: team)
                    case .announcements:
                        announcementsTabContent
                    case .chat:
                        broadcastChatContent(team: team)
                    }
                }
            }
            .navigationBarHidden(true)
            .task {
                if let teamId = viewModel.resolvedTeamId() {
                    await viewModel.fetchTeamData(teamId: teamId)
                    await viewModel.fetchMessages(teamId: teamId)
                }
            }
            .sheet(isPresented: $showingTeamInfoSheet) {
                teamInfoSheet(team: team)
            }
            .sheet(isPresented: $showingRankSheet) {
                rankAssignmentSheet
            }
            .sheet(isPresented: $showingAnnouncementSheet) {
                announcementSheet
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    // MARK: - Top Bars & Floating Dock

    private func telegramBroadcastTopBar(team: Team) -> some View {
        HStack(spacing: 10) {
            Button {
                viewModel.screen = .lobby
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.weight(.semibold))
                    Text("\(max(viewModel.messages.count, 1))")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(TelegramPalette.accent(isDark: isDark)))
                        .foregroundColor(.white)
                }
                .foregroundColor(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)

            Button {
                showingTeamInfoSheet = true
            } label: {
                VStack(spacing: 1) {
                    Text(team.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Text("\(max(viewModel.members.count, team.memberIds.count)) members")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)

            Button {
                viewModel.screen = .userProfile
            } label: {
                teamAvatar(team: team, size: 38)
                    .overlay(Circle().stroke(.white.opacity(0.22), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var telegramFloatingDock: some View {
        HStack(spacing: 6) {
            ForEach(TeamTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                let badgeCount: Int = {
                    switch tab {
                    case .members: return viewModel.members.count
                    case .announcements: return viewModel.announcements.count
                    case .chat: return viewModel.messages.count
                    }
                }()

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 15, weight: .semibold))
                            if badgeCount > 0 {
                                Text(badgeCount > 99 ? "99+" : "\(badgeCount)")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Color.red, in: Capsule())
                                    .offset(x: 9, y: -6)
                            }
                        }
                        Text(tab.rawValue)
                            .font(.caption.weight(isSelected ? .semibold : .medium))
                            .lineLimit(1)
                    }
                    .foregroundColor(isSelected ? TelegramPalette.accent(isDark: isDark) : .primary.opacity(0.75))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(isSelected ? TelegramPalette.pillGlass(isDark: isDark) : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule().stroke(Color.white.opacity(isDark ? 0.14 : 0.45), lineWidth: 1)
        )
    }

    private func teamHeaderCard(team: Team) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.screen = .lobby
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(TelegramPalette.accent(isDark: isDark))
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)

            Button {
                showingTeamInfoSheet = true
            } label: {
                HStack(spacing: 12) {
                    teamAvatar(team: team, size: 52)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 5) {
                            Text(team.name)
                                .font(.headline.weight(.semibold))
                                .foregroundColor(.primary)
                            if viewModel.isSuperAdmin {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.caption)
                                    .foregroundColor(TelegramPalette.accent(isDark: isDark))
                            }
                        }
                        Text(team.bio.isEmpty ? "Beat Team" : team.bio)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "info.circle")
                        .foregroundColor(.secondary)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(TelegramPalette.card(isDark: isDark))
                )
            }
            .buttonStyle(.plain)

            Button {
                viewModel.screen = .userProfile
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.title3)
                    .foregroundColor(TelegramPalette.accent(isDark: isDark))
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Tabs

    private func membersTabContent(team: Team) -> some View {
        ScrollView {
            VStack(spacing: 10) {
                SectionHeader(title: "\(L10n.membersList) (\(viewModel.members.count))")

                if viewModel.members.isEmpty {
                    EmptyState(icon: "person.2.slash", title: L10n.membersList, subtitle: team.inviteCode)
                } else {
                    ForEach(viewModel.members) { member in
                        let memberId = member.id
                        let isBanned = member.isBanned
                        let isVerified = member.isVerified
                        let isAdmin = member.role == .admin || member.role == .superAdmin
                        let canModerate = viewModel.isCurrentUserAdmin && memberId != viewModel.currentUser?.id
                        let canManageAdmin = viewModel.isSuperAdmin && memberId != viewModel.currentUser?.id

                        MemberRow(
                            member: member,
                            isDark: isDark,
                            canManageAdmin: canManageAdmin,
                            onBanUnban: canModerate ? { triggerBanToggle(userId: memberId, isBanned: isBanned) } : nil,
                            onSetRank: viewModel.isCurrentUserAdmin ? {
                                rankMember = member
                                rankTitle = member.rank ?? ""
                                rankColorHex = member.rankColorHex ?? "#0088CC"
                                showingRankSheet = true
                            } : nil,
                            onToggleAdmin: canManageAdmin ? { triggerAdminToggle(userId: memberId, isAdmin: isAdmin) } : nil,
                            onToggleVerified: viewModel.isCurrentUserAdmin ? {
                                triggerVerifiedToggle(userId: memberId, verified: !isVerified)
                            } : nil
                        )
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .refreshable { await viewModel.refreshTeamData() }
    }

    private var announcementsTabContent: some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack {
                    SectionHeader(title: L10n.announcementsAdmin)
                    if viewModel.isCurrentUserAdmin {
                        Button("New") { showingAnnouncementSheet = true }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(TelegramPalette.accent(isDark: isDark))
                            .padding(.trailing, 14)
                    }
                }

                if viewModel.announcements.isEmpty {
                    EmptyState(icon: "megaphone", title: L10n.noAnnouncements, subtitle: L10n.noAnnouncementsDesc)
                } else {
                    ForEach(viewModel.announcements) { ann in
                        let annId = ann.id
                        AnnouncementRow(announcement: ann, isDark: isDark)
                            .contextMenu {
                                if viewModel.isCurrentUserAdmin {
                                    Button(role: .destructive) {
                                        triggerDeleteAnnouncement(id: annId)
                                    } label: {
                                        Label(L10n.deleteAnnouncement, systemImage: "trash")
                                    }
                                }
                            }
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .refreshable { await viewModel.refreshTeamData() }
    }

    private func broadcastChatContent(team: Team) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 10) {
                    if viewModel.messages.isEmpty {
                        EmptyState(
                            icon: "bubble.left.and.bubble.right",
                            title: "Broadcast Channel",
                            subtitle: "Only admins can post messages in this channel."
                        )
                        .padding(.top, 20)
                    } else {
                        ForEach(viewModel.messages) { msg in
                            let isMine = msg.senderId == viewModel.currentUser?.id
                            VStack(alignment: isMine ? .trailing : .leading, spacing: 4) {
                                Text(msg.senderName)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(TelegramPalette.accent(isDark: isDark))
                                Text(msg.text)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text(msg.createdAt.formatted(.dateTime.hour().minute()))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(isMine ? TelegramPalette.outgoingBubble(isDark: isDark) : TelegramPalette.card(isDark: isDark))
                            )
                            .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
                        }
                    }
                }
                .padding(12)
            }

            if viewModel.isCurrentUserAdmin {
                HStack(spacing: 8) {
                    Button {
                        // Hook attachment picker if needed
                    } label: {
                        Image(systemName: "paperclip")
                            .foregroundColor(.secondary)
                            .padding(10)
                    }

                    teamAvatar(team: team, size: 28)

                    TextField("Broadcast", text: $chatDraft)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)

                    Button {
                        isMutedBroadcast.toggle()
                    } label: {
                        Image(systemName: isMutedBroadcast ? "bell.slash.fill" : "bell.fill")
                            .foregroundColor(.secondary)
                            .padding(6)
                    }

                    Button {
                        let text = chatDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !text.isEmpty else { return }
                        chatDraft = ""
                        triggerSendMessage(text)
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(9)
                            .background(Circle().fill(TelegramPalette.accent(isDark: isDark)))
                    }
                    .disabled(chatDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill").font(.caption).foregroundColor(.secondary)
                    Text("Broadcast channel • Read only for members")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
            }
        }
    }

    // MARK: - Actions

    private func triggerBanToggle(userId: String, isBanned: Bool) {
        Task { @MainActor in
            if isBanned { await viewModel.unbanUser(userId) } else { await viewModel.banUser(userId) }
        }
    }

    private func triggerAdminToggle(userId: String, isAdmin: Bool) {
        Task { @MainActor in
            if isAdmin { await viewModel.removeAdmin(userId) } else { await viewModel.makeAdmin(userId) }
        }
    }

    private func triggerVerifiedToggle(userId: String, verified: Bool) {
        Task { @MainActor in
            await viewModel.setVerifiedTick(for: userId, isVerified: verified)
        }
    }

    private func triggerDeleteAnnouncement(id: String) {
        Task { @MainActor in await viewModel.deleteAnnouncement(id) }
    }

    private func triggerSendMessage(_ text: String) {
        Task { @MainActor in await viewModel.sendMessage(text) }
    }

    // MARK: - Sheets

    private func teamInfoSheet(team: Team) -> some View {
        NavigationStack {
            List {
                Section("Team") {
                    HStack { Spacer(); teamAvatar(team: team, size: 84); Spacer() }
                        .listRowBackground(Color.clear)
                    LabeledContent("Name", value: team.name)
                    LabeledContent("Bio", value: team.bio.isEmpty ? "Beat Team" : team.bio)
                    LabeledContent("Invite Code", value: team.inviteCode)
                }
            }
            .navigationTitle("Team Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showingTeamInfoSheet = false }
                }
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private var rankAssignmentSheet: some View {
        NavigationStack {
            Form {
                if let member = rankMember {
                    Section("Member") {
                        Text(member.displayName).font(.headline)
                        Text("@\(member.username)").foregroundColor(.secondary)
                    }
                    Section("Custom Rank") {
                        TextField(L10n.setRankTitle, text: $rankTitle)
                        TextField(L10n.setRankColor, text: $rankColorHex)
                    }
                }
            }
            .navigationTitle(L10n.setRank)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L10n.cancel) { closeRankSheet() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.setRankButton) {
                        guard let member = rankMember, !rankTitle.isEmpty else { return }
                        let userId = member.id, title = rankTitle, colorHex = rankColorHex
                        Task { @MainActor in
                            await viewModel.setRank(for: userId, title: title, colorHex: colorHex)
                            closeRankSheet()
                        }
                    }
                    .disabled(rankTitle.isEmpty)
                }
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private var announcementSheet: some View {
        NavigationStack {
            Form {
                Section("Announcement") {
                    TextField("Title", text: $announcementTitle)
                    TextField("Message", text: $announcementMessage, axis: .vertical).lineLimit(3...6)
                }
            }
            .navigationTitle(L10n.announcementsAdmin)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L10n.cancel) { showingAnnouncementSheet = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let title = announcementTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                        let message = announcementMessage.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !title.isEmpty, !message.isEmpty else { return }
                        Task { @MainActor in
                            await viewModel.postAnnouncement(title: title, message: message)
                            announcementTitle = ""
                            announcementMessage = ""
                            showingAnnouncementSheet = false
                        }
                    }
                    .disabled(announcementTitle.isEmpty || announcementMessage.isEmpty)
                }
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private func teamAvatar(team: Team, size: CGFloat) -> some View {
        Group {
            if let urlString = team.profileImageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in image.resizable().scaledToFill() }
                placeholder: { avatarFallback(letter: String(team.name.prefix(1)), size: size) }
            } else {
                avatarFallback(letter: String(team.name.prefix(1)), size: size)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }

    private func avatarFallback(letter: String, size: CGFloat) -> some View {
        Circle()
            .fill(TelegramPalette.accent(isDark: isDark).opacity(0.18))
            .frame(width: size, height: size)
            .overlay(
                Text(letter.uppercased())
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundColor(TelegramPalette.accent(isDark: isDark))
            )
    }

    private func closeRankSheet() {
        showingRankSheet = false
        rankMember = nil
        rankTitle = ""
        rankColorHex = "#0088CC"
    }
}

// MARK: - Supporting Views

struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack {
            Text(title).font(.footnote.weight(.semibold)).foregroundColor(.secondary)
            Spacer()
        }
        .padding(.horizontal, 14)
    }
}

struct EmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 32)).foregroundColor(.secondary)
            Text(title).font(.subheadline.weight(.semibold))
            Text(subtitle).font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
    }
}

struct AnnouncementRow: View {
    let announcement: Announcement
    var isDark: Bool = true
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(announcement.title).font(.subheadline.weight(.semibold))
            Text(announcement.message).font(.body).foregroundColor(.primary)
            HStack {
                Text(announcement.postedBy).font(.caption).foregroundColor(.secondary)
                Spacer()
                Text(announcement.createdAt.formatted(.dateTime.hour().minute())).font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(TelegramPalette.card(isDark: isDark)))
        .padding(.horizontal, 12)
    }
}

struct RankRow: View {
    let rank: Rank
    var isDark: Bool = true
    var body: some View {
        HStack(spacing: 10) {
            RankBadge(rank: rank.title, colorHex: rank.colorHex)
            Text(rank.title).font(.subheadline.weight(.medium))
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(TelegramPalette.card(isDark: isDark)))
        .padding(.horizontal, 12)
    }
}

struct MemberRow: View {
    let member: User
    var isDark: Bool = true
    var canManageAdmin: Bool = false
    var onBanUnban: (() -> Void)?
    var onSetRank: (() -> Void)?
    var onToggleAdmin: (() -> Void)?
    var onToggleVerified: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(TelegramPalette.accent(isDark: isDark).opacity(0.16))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(String(member.displayName.prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundColor(TelegramPalette.accent(isDark: isDark))
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(member.displayName).font(.subheadline.weight(.semibold))
                    if member.isVerified || member.isPremium || member.role == .admin || member.role == .superAdmin {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundColor(TelegramPalette.accent(isDark: isDark))
                    }
                    if member.isBanned {
                        Text(L10n.bannedLabel).font(.caption2.weight(.bold)).foregroundColor(.red)
                    }
                }

                HStack(spacing: 6) {
                    Text("@\(member.username)").font(.caption).foregroundColor(.secondary)
                    if let rank = member.rank, !rank.isEmpty {
                        RankBadge(rank: rank, colorHex: member.rankColorHex)
                    }
                }
            }

            Spacer()

            Menu {
                if let onSetRank { Button(L10n.setRank, action: onSetRank) }
                if let onToggleVerified {
                    Button(member.isVerified ? "Remove Blue Tick" : "Give Blue Tick", action: onToggleVerified)
                }
                if canManageAdmin, let onToggleAdmin {
                    let isAdmin = member.role == .admin || member.role == .superAdmin
                    Button(isAdmin ? "Demote Admin" : "Make Admin", action: onToggleAdmin)
                }
                if let onBanUnban {
                    Button(role: .destructive, action: onBanUnban) {
                        Text(member.isBanned ? L10n.unbanLabel : L10n.banLabel)
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle").foregroundColor(.secondary)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(TelegramPalette.card(isDark: isDark)))
        .padding(.horizontal, 12)
        .opacity(member.isBanned ? 0.58 : 1)
    }
}

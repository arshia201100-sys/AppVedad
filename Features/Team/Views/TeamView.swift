//
//  TeamView.swift
//  VedadTeamApp
//

import SwiftUI
import PhotosUI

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

struct TeamView: View {
    @EnvironmentObject var viewModel: AuthViewModel

    @State private var selectedTab: TeamTab = .members
    @State private var rankMember: User?
    @State private var rankTitle: String = ""
    @State private var rankColorHex: String = "#FFFFFF"
    @State private var showingRankSheet = false
    @State private var showingTeamInfoSheet = false
    @State private var showingAnnouncementSheet = false
    @State private var announcementTitle = ""
    @State private var announcementMessage = ""

    // Chat + Photo Picker
    @State private var chatDraft = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var pendingPhotoData: Data?
    @State private var pendingPhotoPreview: UIImage?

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
                LiquidGlassBackdrop(isDark: isDark)

                VStack(spacing: 0) {
                    if selectedTab == .chat {
                        chatTopCapsuleBar(team: team)
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                    } else {
                        teamHeaderGlass(team: team)
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                    }

                    floatingGlassDock
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)

                    switch selectedTab {
                    case .members:
                        membersTab(team: team)
                    case .announcements:
                        announcementsTab
                    case .chat:
                        teamChatTab(team: team)
                    }
                }
            }
            .navigationBarHidden(true)
            .background(photoSelectionObserver)
            .task {
                if let teamId = viewModel.resolvedTeamId() {
                    await viewModel.fetchTeamData(teamId: teamId)
                    await viewModel.fetchMessages(teamId: teamId)
                }
            }
            .sheet(isPresented: $showingTeamInfoSheet) { teamInfoSheet(team: team) }
            .sheet(isPresented: $showingRankSheet) { rankAssignmentSheet }
            .sheet(isPresented: $showingAnnouncementSheet) { announcementSheet }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    @ViewBuilder
    private var photoSelectionObserver: some View {
        if #available(iOS 17.0, *) {
            Color.clear
                .frame(width: 0, height: 0)
                .onChange(of: selectedPhotoItem) { _, newItem in
                    loadSelectedPhoto(newItem)
                }
        } else {
            Color.clear
                .frame(width: 0, height: 0)
                .onChange(of: selectedPhotoItem) { newItem in
                    loadSelectedPhoto(newItem)
                }
        }
    }

    private func loadSelectedPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task { @MainActor in
            if let data = try? await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {
                pendingPhotoData = data
                pendingPhotoPreview = img
            }
        }
    }

    // MARK: - Top Bars & Dock

    private func chatTopCapsuleBar(team: Team) -> some View {
        HStack(spacing: 10) {
            Button {
                viewModel.screen = .lobby
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.subheadline.weight(.semibold))
                    Text("\(viewModel.messages.count)")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(isDark ? Color.white : Color.black))
                        .foregroundColor(isDark ? .black : .white)
                }
                .foregroundColor(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
            }
            .buttonStyle(.plain)

            Button { showingTeamInfoSheet = true } label: {
                VStack(spacing: 1) {
                    Text(team.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Text("\(max(viewModel.members.count, team.memberIds.count)) members • Open chat")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .liquidGlass(cornerRadius: 999, kind: .clear, isDark: isDark)
            }
            .buttonStyle(.plain)

            Button { viewModel.screen = .userProfile } label: {
                avatarCircle(title: team.name, size: 38)
            }
            .buttonStyle(.plain)
        }
    }

    private func teamHeaderGlass(team: Team) -> some View {
        HStack(spacing: 10) {
            Button { viewModel.screen = .lobby } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .padding(11)
                    .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
            }
            .buttonStyle(.plain)

            Button { showingTeamInfoSheet = true } label: {
                HStack(spacing: 12) {
                    avatarCircle(title: team.name, size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(team.name).font(.headline.weight(.semibold)).foregroundColor(.primary)
                            if viewModel.isSuperAdmin {
                                Image(systemName: "checkmark.seal.fill").font(.caption).foregroundColor(.primary)
                            }
                        }
                        Text(team.bio.isEmpty ? "Beat Team" : team.bio)
                            .font(.caption).foregroundColor(.secondary).lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "info.circle").foregroundColor(.secondary)
                }
                .padding(10)
                .liquidGlass(cornerRadius: 20, kind: .regular, isDark: isDark)
            }
            .buttonStyle(.plain)

            Button { viewModel.screen = .userProfile } label: {
                Image(systemName: "person.crop.circle")
                    .font(.title3)
                    .foregroundColor(.primary)
                    .padding(11)
                    .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
            }
            .buttonStyle(.plain)
        }
    }

    private var floatingGlassDock: some View {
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
                    withAnimation(.easeInOut(duration: 0.18)) { selectedTab = tab }
                } label: {
                    HStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.icon).font(.system(size: 14, weight: .semibold))
                            if badgeCount > 0 {
                                Text(badgeCount > 99 ? "99+" : "\(badgeCount)")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(isDark ? .black : .white)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Capsule().fill(isDark ? Color.white : Color.black))
                                    .offset(x: 9, y: -6)
                            }
                        }
                        Text(tab.rawValue).font(.caption.weight(.semibold)).lineLimit(1)
                    }
                    .foregroundColor(isSelected ? (isDark ? .black : .white) : .primary.opacity(0.75))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(isSelected ? (isDark ? Color.white : Color.black) : Color.clear))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .liquidGlass(cornerRadius: 999, kind: .clear, isDark: isDark)
    }

    // MARK: - Tabs

    private func membersTab(team: Team) -> some View {
        ScrollView {
            LazyVStack(spacing: 10) {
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
                            onBanUnban: canModerate ? {
                                handleBanToggle(userId: memberId, isBanned: isBanned)
                            } : nil,
                            onSetRank: viewModel.isCurrentUserAdmin ? {
                                rankMember = member
                                rankTitle = member.rank ?? ""
                                rankColorHex = member.rankColorHex ?? "#FFFFFF"
                                showingRankSheet = true
                            } : nil,
                            onToggleAdmin: canManageAdmin ? {
                                handleAdminToggle(userId: memberId, isAdmin: isAdmin)
                            } : nil,
                            onToggleVerified: viewModel.isCurrentUserAdmin ? {
                                handleVerifiedToggle(userId: memberId, verified: !isVerified)
                            } : nil
                        )
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .refreshable { await viewModel.refreshTeamData() }
    }

    private var announcementsTab: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                HStack {
                    SectionHeader(title: L10n.announcementsAdmin)
                    if viewModel.isCurrentUserAdmin {
                        Button("New") { showingAnnouncementSheet = true }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primary)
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
                                        handleDeleteAnnouncement(id: annId)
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

    private func teamChatTab(team: Team) -> some View {
        VStack(spacing: 8) {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.messages) { msg in
                        let isMine = msg.senderId == viewModel.currentUser?.id
                        HStack {
                            if isMine { Spacer(minLength: 48) }

                            VStack(alignment: .leading, spacing: 5) {
                                Text(msg.senderName)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(.secondary)

                                Text(msg.text)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(msg.createdAt.formatted(.dateTime.hour().minute()))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .frame(maxWidth: 290, alignment: .leading)
                            .liquidGlass(
                                cornerRadius: 18,
                                kind: isMine ? .interactive : .regular,
                                isDark: isDark
                            )

                            if !isMine { Spacer(minLength: 48) }
                        }
                        .id(msg.id)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }

            if let preview = pendingPhotoPreview {
                HStack(spacing: 10) {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 54, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Text("Photo ready to send")
                        .font(.caption.weight(.medium))
                    Spacer()
                    Button {
                        pendingPhotoData = nil
                        pendingPhotoPreview = nil
                        selectedPhotoItem = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                    }
                }
                .padding(10)
                .liquidGlass(cornerRadius: 16, kind: .regular, isDark: isDark)
                .padding(.horizontal, 12)
            }

            HStack(spacing: 8) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Image(systemName: "paperclip")
                        .foregroundColor(.primary)
                        .padding(8)
                }

                avatarCircle(title: team.name, size: 28)

                TextField("Message team...", text: $chatDraft)
                    .padding(.vertical, 8)

                Button {
                    let text = chatDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    let hasPhoto = pendingPhotoData != nil
                    guard !text.isEmpty || hasPhoto else { return }
                    chatDraft = ""
                    pendingPhotoData = nil
                    pendingPhotoPreview = nil
                    selectedPhotoItem = nil

                    let outbound = text.isEmpty ? "[Photo]" : text
                    handleSendMessage(outbound)
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(isDark ? .black : .white)
                        .padding(9)
                        .background(Circle().fill(isDark ? Color.white : Color.black))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .liquidGlass(cornerRadius: 999, kind: .interactive, isDark: isDark)
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
    }

    // MARK: - Actions

    private func handleBanToggle(userId: String, isBanned: Bool) {
        Task { @MainActor in
            if isBanned {
                await viewModel.unbanUser(userId)
            } else {
                await viewModel.banUser(userId)
            }
        }
    }

    private func handleAdminToggle(userId: String, isAdmin: Bool) {
        Task { @MainActor in
            if isAdmin {
                await viewModel.removeAdmin(userId)
            } else {
                await viewModel.makeAdmin(userId)
            }
        }
    }

    private func handleVerifiedToggle(userId: String, verified: Bool) {
        Task { @MainActor in
            await viewModel.setVerifiedTick(for: userId, isVerified: verified)
        }
    }

    private func handleDeleteAnnouncement(id: String) {
        Task { @MainActor in
            await viewModel.deleteAnnouncement(id)
        }
    }

    private func handleSendMessage(_ text: String) {
        Task { @MainActor in
            await viewModel.sendMessage(text)
        }
    }

    // MARK: - Helpers & Sheets

    private func avatarCircle(title: String, size: CGFloat) -> some View {
        Circle()
            .fill(.ultraThinMaterial)
            .frame(width: size, height: size)
            .overlay(
                Text(String(title.prefix(1)).uppercased())
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(.primary)
            )
            .overlay(Circle().stroke(Color.primary.opacity(0.14), lineWidth: 0.8))
    }

    private func teamInfoSheet(team: Team) -> some View {
        NavigationStack {
            List {
                Section("Team") {
                    LabeledContent("Name", value: team.name)
                    LabeledContent("Bio", value: team.bio.isEmpty ? "Beat Team" : team.bio)
                    LabeledContent("Invite Code", value: team.inviteCode)
                }
            }
            .navigationTitle("Team Info")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showingTeamInfoSheet = false } } }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private var rankAssignmentSheet: some View {
        NavigationStack {
            Form {
                if let member = rankMember {
                    Section("Member") { Text(member.displayName); Text("@\(member.username)").foregroundColor(.secondary) }
                    Section("Custom Rank") {
                        TextField(L10n.setRankTitle, text: $rankTitle)
                        TextField(L10n.setRankColor, text: $rankColorHex)
                    }
                }
            }
            .navigationTitle(L10n.setRank)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L10n.cancel) { showingRankSheet = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.setRankButton) {
                        guard let member = rankMember, !rankTitle.isEmpty else { return }
                        let id = member.id, title = rankTitle, color = rankColorHex
                        Task { @MainActor in
                            await viewModel.setRank(for: id, title: title, colorHex: color)
                            showingRankSheet = false
                        }
                    }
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L10n.cancel) { showingAnnouncementSheet = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        let t = announcementTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                        let m = announcementMessage.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty, !m.isEmpty else { return }
                        Task { @MainActor in
                            await viewModel.postAnnouncement(title: t, message: m)
                            announcementTitle = ""; announcementMessage = ""; showingAnnouncementSheet = false
                        }
                    }
                }
            }
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack { Text(title).font(.footnote.weight(.semibold)).foregroundColor(.secondary); Spacer() }
            .padding(.horizontal, 14)
    }
}

struct EmptyState: View {
    let icon: String, title: String, subtitle: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 32)).foregroundColor(.secondary)
            Text(title).font(.subheadline.weight(.semibold))
            Text(subtitle).font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .padding(20).frame(maxWidth: .infinity)
    }
}

struct AnnouncementRow: View {
    let announcement: Announcement
    var isDark: Bool = true
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(announcement.title).font(.subheadline.weight(.semibold))
            Text(announcement.message).font(.body)
            HStack {
                Text(announcement.postedBy).font(.caption).foregroundColor(.secondary)
                Spacer()
                Text(announcement.createdAt.formatted(.dateTime.hour().minute())).font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(cornerRadius: 16, kind: .regular, isDark: isDark)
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

    private var showsVerifiedTick: Bool {
        member.isVerified || member.role == .superAdmin
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 44, height: 44)
                .overlay(Text(String(member.displayName.prefix(1)).uppercased()).font(.headline))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(member.displayName).font(.subheadline.weight(.semibold))
                    if showsVerifiedTick {
                        Image(systemName: "checkmark.seal.fill").font(.caption).foregroundColor(.primary)
                    }
                    if member.isBanned {
                        Text(L10n.bannedLabel).font(.caption2.weight(.bold)).foregroundColor(.secondary)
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
        .liquidGlass(cornerRadius: 16, kind: .regular, isDark: isDark)
        .padding(.horizontal, 12)
        .opacity(member.isBanned ? 0.55 : 1)
    }
}

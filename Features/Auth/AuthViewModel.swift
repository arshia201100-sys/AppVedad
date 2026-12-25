//
//  AuthViewModel.swift
//  VedadTeamApp
//

import SwiftUI
import SocketIO

@MainActor
final class AuthViewModel: ObservableObject {
    enum AppScreen: String, CaseIterable {
        case splash, teamCodeLogin, profileSetup, requestSent, lobby, team, chat, userProfile, settings
    }

    // MARK: - Dependencies
    private let networkService: NetworkService
    private let router: AppRouter
    private let locale: LocaleViewModel
    private let storage = AuthStorage.shared
    private let defaults = UserDefaults.standard

    private let darkModeKey = "vedad_dark_mode"

    // Socket.IO for real-time chat
    private var socketManager: SocketManager?
    private var socket: SocketIOClient?

    // MARK: - Navigation State
    @Published var screen: AppScreen = .splash
    @Published var isDarkMode: Bool = true

    // MARK: - Loading & Error
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var connectionStatusText: String?

    // MARK: - Data
    @Published var currentUser: User?
    @Published var currentTeam: Team?
    @Published var teams: [Team] = []
    @Published var members: [User] = []
    @Published var announcements: [Announcement] = []
    @Published var ranks: [Rank] = []
    @Published var messages: [ChatMessage] = []

    /// Team received from a successful team-code validation, awaiting profile setup.
    private var pendingTeam: Team?
    private var pendingInviteCode: String?
    private var pendingIsOwnerInvite: Bool = false

    var colorScheme: ColorScheme? { isDarkMode ? .dark : .light }
    var isLoggedIn: Bool { storage.token != nil }

    init(networkService: NetworkService = APIClient(baseURL: APIConfig.baseURL),
         router: AppRouter? = nil,
         locale: LocaleViewModel? = nil) {
        self.networkService = networkService
        self.router = router ?? AppRouter()
        self.locale = locale ?? LocaleViewModel.shared
        if defaults.object(forKey: darkModeKey) == nil {
            self._isDarkMode = Published(initialValue: true)
        } else {
            self._isDarkMode = Published(initialValue: defaults.bool(forKey: darkModeKey))
        }
    }

    deinit {
        let activeSocket = socket
        let activeManager = socketManager
        Task { @MainActor in
            activeSocket?.disconnect()
            _ = activeManager
        }
    }

    // MARK: - Connection Diagnostics

    func runConnectionCheck(code: String = "org12-ZXVedadx") async {
        guard let client = networkService as? APIClient else {
            connectionStatusText = "NetworkService is not APIClient"
            return
        }
        isLoading = true
        defer { isLoading = false }

        let diag = await client.diagnoseConnection(testCode: code)
        if let err = diag.errorDescription {
            connectionStatusText = "قطع | \(diag.baseURL) | \(err)"
        } else {
            connectionStatusText = "وصل | health:\(diag.healthStatus ?? -1) validate:\(diag.validateStatus ?? -1) | \(diag.rawBody)"
        }
    }

    // MARK: - Session

    func restoreSession() {
        guard let token = storage.token else {
            screen = .teamCodeLogin
            return
        }
        if let client = networkService as? APIClient {
            client.authToken = token
        }
        Task {
            let meOk = await fetchMe()
            if meOk, let teamId = currentUser?.teamId, !teamId.isEmpty {
                await fetchTeamData(teamId: teamId)
                screen = .lobby
                connectSocket(teamId: teamId)
            } else {
                clearSession()
                screen = .teamCodeLogin
            }
        }
    }

    private func setAuthToken(_ token: String, userId: String) {
        storage.token = token
        storage.userId = userId
        if let client = networkService as? APIClient {
            client.authToken = token
        }
    }

    private func clearSession() {
        storage.clear()
        disconnectSocket()
        currentUser = nil
        currentTeam = nil
        pendingTeam = nil
        pendingInviteCode = nil
        pendingIsOwnerInvite = false
        members = []
        announcements = []
        ranks = []
        messages = []
        screen = .teamCodeLogin
    }

    // MARK: - Helpers

    private func unwrap<T>(_ response: APIResponse<T>) throws -> T {
        guard response.success, let data = response.data else {
            throw NetworkError.serverError(response.message ?? response.error ?? L10n.errorUnknown)
        }
        return data
    }

    private func handleError(_ error: Error) {
        if let netError = error as? NetworkError {
            errorMessage = netError.errorDescription ?? error.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
        #if DEBUG
        print("[AuthViewModel] Error: \(error)")
        #endif
        isLoading = false
    }

    private func run<T>(_ block: () async throws -> T) async -> T? {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            return try await block()
        } catch {
            handleError(error)
            return nil
        }
    }

    // MARK: - Navigation

    func navigateTo(_ route: AppRoute) { router.push(route) }
    func pop() { router.pop() }
    func popToRoot() { router.popToRoot() }

    // MARK: - Auth: Team Code

    func validateTeamCode(_ code: String) async -> Bool {
        let normalized = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return false }
        return await run {
            let response: APIResponse<ValidatedTeam> = try await networkService.request(
                AuthEndpoint.validateTeamCode(normalized)
            )
            let team = try unwrap(response)
            let resolvedInvite = team.inviteCode.isEmpty ? "org12-ZXVedadx" : team.inviteCode
            let resolvedBio = team.teamBio.isEmpty ? "Beat Team" : team.teamBio
            pendingInviteCode = resolvedInvite
            pendingIsOwnerInvite = team.isOwnerInvite ?? false
            pendingTeam = Team(
                id: team.teamId,
                name: team.teamName,
                bio: resolvedBio,
                profileImageURL: nil,
                inviteCode: resolvedInvite,
                ownerId: "",
                adminIds: [],
                memberIds: [],
                announcement: nil
            )
            return true
        } ?? false
    }

    func setTeam(by code: String) {
        _ = code
        currentTeam = pendingTeam
    }

    // MARK: - Auth: Profile Setup

    func submitProfile(displayName: String, username: String, bio: String, password: String) async {
        guard let teamId = pendingTeam?.id else {
            errorMessage = L10n.errorUnknown
            return
        }

        let resolvedBio = bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (pendingTeam?.bio ?? "Beat Team")
            : bio

        let result = await run {
            let response: APIResponse<FlexibleAuthResult> = try await networkService.request(
                AuthEndpoint.setupProfile(displayName: displayName,
                                          username: username,
                                          bio: resolvedBio,
                                          teamId: teamId,
                                          password: password)
            )
            let payload = try unwrap(response)
            guard let token = payload.resolvedToken, !token.isEmpty else {
                throw NetworkError.serverError("توکن ثبت‌نام از سرور دریافت نشد")
            }
            return (token: token, user: payload.user)
        }

        guard let result else { return }

        setAuthToken(result.token, userId: result.user.id)
        storage.username = result.user.username

        var user = User(from: result.user)
        if user.teamId == nil || user.teamId?.isEmpty == true {
            user.teamId = teamId
        }
        currentUser = user
        currentTeam = pendingTeam
        pendingTeam = nil
        pendingInviteCode = nil
        pendingIsOwnerInvite = false

        if let team = currentTeam {
            await fetchTeamData(teamId: team.id)
            connectSocket(teamId: team.id)
        }

        screen = .requestSent
    }

    func login(username: String, password: String) async {
        let result = await run {
            let response: APIResponse<FlexibleAuthResult> = try await networkService.request(
                AuthEndpoint.login(username: username, password: password)
            )
            let payload = try unwrap(response)
            guard let token = payload.resolvedToken, !token.isEmpty else {
                throw NetworkError.serverError("توکن ورود از سرور دریافت نشد")
            }
            return (token: token, user: payload.user)
        }

        guard let result else { return }

        setAuthToken(result.token, userId: result.user.id)
        storage.username = result.user.username

        let user = User(from: result.user)
        currentUser = user

        if let teamId = user.teamId, !teamId.isEmpty {
            await fetchTeamData(teamId: teamId)
            connectSocket(teamId: teamId)
        } else if let fallbackTeam = currentTeam {
            await fetchTeamData(teamId: fallbackTeam.id)
            connectSocket(teamId: fallbackTeam.id)
        }

        screen = .lobby
    }

    @discardableResult
    private func fetchMe() async -> Bool {
        return await run {
            let response: APIResponse<UserDTO> = try await networkService.request(AuthEndpoint.me)
            let dto = try unwrap(response)
            currentUser = User(from: dto)
            return true
        } ?? false
    }

    // MARK: - Team Data

    func fetchTeamData(teamId: String) async {
        _ = await run {
            let response: APIResponse<TeamDTO> = try await networkService.request(TeamEndpoint.team(teamId))
            let dto = try unwrap(response)

            let resolvedBio: String = {
                let value = (dto.bio ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                return value.isEmpty ? "Beat Team" : value
            }()

            let resolvedInviteCode: String = {
                let value = (dto.inviteCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                return value.isEmpty ? "org12-ZXVedadx" : value
            }()

            currentTeam = Team(
                id: dto.id,
                name: dto.name,
                bio: resolvedBio,
                profileImageURL: dto.profileImageUrl,
                inviteCode: resolvedInviteCode,
                ownerId: dto.ownerId ?? "",
                adminIds: dto.adminIds ?? [],
                memberIds: dto.memberIds ?? [],
                announcement: dto.announcement
            )

            members = (dto.members ?? []).map { User(from: $0) }
            announcements = (dto.announcements ?? []).map { Announcement(from: $0) }
            ranks = members
                .filter { $0.rank != nil }
                .map { Rank(id: $0.id, title: $0.rank!, colorHex: $0.rankColorHex ?? "#9AA0A6", assignedTo: $0.id) }
        }
    }

    func refreshTeamData() async {
        guard let teamId = currentTeam?.id ?? currentUser?.teamId, !teamId.isEmpty else { return }
        await fetchTeamData(teamId: teamId)
    }

    // MARK: - Team Moderation

    func toggleDarkMode() {
        isDarkMode.toggle()
        defaults.set(isDarkMode, forKey: darkModeKey)
    }

    func setRank(for userId: String, title: String, colorHex: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let response: APIResponse<RankUpdateDTO> = try await networkService.request(
                TeamEndpoint.setRank(teamId: teamId, userId: userId, title: title, colorHex: colorHex)
            )
            _ = try unwrap(response)
            await refreshTeamData()
        }
    }

    func banUser(_ userId: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.ban(teamId: teamId, userId: userId))
            await refreshTeamData()
        }
    }

    func unbanUser(_ userId: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.unban(teamId: teamId, userId: userId))
            await refreshTeamData()
        }
    }

    func togglePremium(for userId: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                TeamEndpoint.premium(teamId: teamId, userId: userId, isPremium: true)
            )
            await refreshTeamData()
        }
    }

    func makeAdmin(_ userId: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.makeAdmin(teamId: teamId, userId: userId))
            await refreshTeamData()
        }
    }

    func removeAdmin(_ userId: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.removeAdmin(teamId: teamId, userId: userId))
            await refreshTeamData()
        }
    }

    func postAnnouncement(title: String, message: String) async {
        guard let teamId = currentTeam?.id else { return }
        _ = await run {
            let response: APIResponse<AnnouncementDTO> = try await networkService.request(
                TeamEndpoint.createAnnouncement(teamId: teamId, title: title, message: message)
            )
            _ = try unwrap(response)
            await refreshTeamData()
        }
    }

    // MARK: - User

    func updateProfile(displayName: String? = nil, bio: String? = nil, profileImageUrl: String? = nil) async {
        _ = await run {
            let response: APIResponse<UserDTO> = try await networkService.request(
                UserEndpoint.updateProfile(displayName: displayName, bio: bio, profileImageUrl: profileImageUrl)
            )
            let dto = try unwrap(response)
            currentUser = User(from: dto)
        }
    }

    func uploadAvatar(imageData: Data) async {
        guard let client = networkService as? APIClient else { return }
        _ = await run {
            let response: APIResponse<AvatarUploadDTO> = try await client.upload(
                AvatarUploadEndpoint(),
                fileData: imageData,
                fileName: "avatar.jpg",
                mimeType: "image/jpeg"
            )
            let dto = try unwrap(response)
            currentUser = User(from: dto.user)
            if let teamId = currentTeam?.id ?? currentUser?.teamId, !teamId.isEmpty {
                await fetchTeamData(teamId: teamId)
            }
        }
    }

    func changePassword(currentPassword: String, newPassword: String) async {
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                UserEndpoint.changePassword(currentPassword: currentPassword, newPassword: newPassword)
            )
        }
    }

    func requestVerifiedTick() async {
        _ = await run {
            let response: APIResponse<VerifiedTickDTO> = try await networkService.request(UserEndpoint.requestVerifiedTick)
            let dto = try unwrap(response)
            if dto.verified {
                currentUser?.isVerified = true
            }
        }
    }

    func fetchSettings() async {
        _ = await run {
            let _: APIResponse<SettingsDTO> = try await networkService.request(UserEndpoint.settings)
        }
    }

    func saveSettings(notifications: Bool, profileColor: String, darkMode: Bool, language: String) async {
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                UserEndpoint.updateSettings(notifications: notifications,
                                            profileColor: profileColor,
                                            darkMode: darkMode,
                                            language: language)
            )
            isDarkMode = darkMode
            defaults.set(darkMode, forKey: darkModeKey)
        }
    }

    // MARK: - Chat (real-time via Socket.IO + REST)

    func fetchMessages(teamId: String, limit: Int = 50) async {
        _ = await run {
            let response: APIResponse<MessagesDTO> = try await networkService.request(
                ChatEndpoint.messages(teamId: teamId, limit: limit, before: nil)
            )
            let dto = try unwrap(response)
            messages = dto.messages.map { ChatMessage(from: $0) }
        }
    }

    func sendMessage(_ text: String) async {
        guard let teamId = currentTeam?.id else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if socket?.status == .connected {
            socket?.emit("send-message", ["teamId": teamId, "text": trimmed])
        } else {
            _ = await run {
                let response: APIResponse<ChatMessageDTO> = try await networkService.request(
                    ChatEndpoint.sendMessage(teamId: teamId, text: trimmed)
                )
                _ = try unwrap(response)
                await fetchMessages(teamId: teamId)
            }
        }
    }

    func deleteAnnouncement(_ id: String) async {
        guard currentTeam?.id != nil else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(AnnouncementEndpoint.delete(id))
            await refreshTeamData()
        }
    }

    func connectSocket(teamId: String) {
        disconnectSocket()
        guard let url = URL(string: APIConfig.baseURL) else { return }

        var config: SocketIOClientConfiguration = [
            .log(false),
            .compress,
            .reconnects(true),
        ]
        if let token = storage.token {
            config.insert(.extraHeaders(["Authorization": "Bearer \(token)"]))
        }

        socketManager = SocketManager(socketURL: url, config: config)
        socket = socketManager?.defaultSocket

        socket?.on(clientEvent: .connect) { [weak self] _, _ in
            Task { @MainActor in
                self?.socket?.emit("join-team", teamId)
            }
        }

        socket?.on("new-message") { [weak self] data, _ in
            guard let dict = data.first as? [String: Any],
                  let id = dict["id"] as? String,
                  let text = dict["text"] as? String else { return }
            let msg = ChatMessage(
                id: id,
                teamId: dict["teamId"] as? String ?? "",
                senderId: dict["senderId"] as? String ?? "",
                senderName: dict["senderName"] as? String ?? "",
                text: text,
                createdAt: Self.date(from: dict["createdAt"])
            )
            Task { @MainActor in
                let exists = self?.messages.contains(where: { $0.id == id }) ?? false
                if !exists {
                    self?.messages.append(msg)
                }
            }
        }

        socket?.connect()
    }

    func disconnectSocket() {
        socket?.disconnect()
        socket = nil
        socketManager = nil
    }

    private static func date(from value: Any?) -> Date {
        if let str = value as? String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: str) { return date }
            formatter.formatOptions = .withInternetDateTime
            return formatter.date(from: str) ?? Date()
        }
        return Date()
    }

    // MARK: - Computed

    var isCurrentUserAdmin: Bool {
        guard let user = currentUser, let team = currentTeam else { return false }
        return team.adminIds.contains(user.id) || user.role == .superAdmin || user.role == .admin
    }

    var isSuperAdmin: Bool {
        currentUser?.role == .superAdmin
    }

    func logout() {
        clearSession()
    }
}

// MARK: - Endpoints & DTOs

private struct AvatarUploadEndpoint: Endpoint {
    var path: String { "/api/users/avatar" }
    var method: HTTPMethod { .post }
    var headers: [String: String]? { nil }
    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }
}

private struct FlexibleAuthResult: Decodable {
    let user: UserDTO
    let token: String?
    let accessToken: String?

    var resolvedToken: String? {
        token ?? accessToken
    }
}

private struct ValidatedTeam: Decodable {
    let teamId: String
    let teamName: String
    let teamBio: String
    let inviteCode: String
    let isOwnerInvite: Bool?
    let assignedRole: String?
    let memberCount: Int?
}

private struct AvatarUploadDTO: Decodable {
    let user: UserDTO
    let profileImageUrl: String?
}

private struct UserDTO: Decodable {
    let id: String
    let username: String
    let displayName: String
    let bio: String?
    let profileImageUrl: String?
    var teamId: String?
    let rank: String?
    let rankColorHex: String?
    let role: String?
    let isBanned: Bool?
    let isPremium: Bool?
    let isVerified: Bool?
    let createdAt: Date?
}

extension User {
    fileprivate init(from dto: UserDTO) {
        self.id = dto.id
        self.username = dto.username
        self.displayName = dto.displayName
        self.bio = dto.bio ?? ""
        self.profileImageURL = dto.profileImageUrl
        self.teamId = dto.teamId
        self.rank = dto.rank
        self.rankColorHex = dto.rankColorHex
        self.role = UserRole(rawValue: (dto.role ?? "member").lowercased()) ?? .member
        self.isBanned = dto.isBanned ?? false
        self.isPremium = dto.isPremium ?? false
        self.isVerified = dto.isVerified ?? false
        self.createdAt = dto.createdAt ?? Date()
    }
}

private struct TeamDTO: Decodable {
    let id: String
    let name: String
    let bio: String?
    let profileImageUrl: String?
    let inviteCode: String?
    let ownerId: String?
    let adminIds: [String]?
    let memberIds: [String]?
    let announcement: String?
    let members: [UserDTO]?
    let announcements: [AnnouncementDTO]?
}

private struct AnnouncementDTO: Decodable {
    let id: String
    let teamId: String
    let title: String
    let message: String
    let postedBy: String
    let createdAt: Date?
}

extension Announcement {
    fileprivate init(from dto: AnnouncementDTO) {
        self.id = dto.id
        self.teamId = dto.teamId
        self.title = dto.title
        self.message = dto.message
        self.postedBy = dto.postedBy
        self.createdAt = dto.createdAt ?? Date()
    }
}

private struct RankUpdateDTO: Decodable {
    let id: String
    let displayName: String
    let rank: String?
    let rankColorHex: String?
}

private struct MessagesDTO: Decodable {
    let messages: [ChatMessageDTO]
    let count: Int?
}

private struct ChatMessageDTO: Decodable {
    let id: String
    let teamId: String
    let senderId: String
    let senderName: String
    let text: String
    let createdAt: Date?
}

extension ChatMessage {
    fileprivate init(from dto: ChatMessageDTO) {
        self.id = dto.id
        self.teamId = dto.teamId
        self.senderId = dto.senderId
        self.senderName = dto.senderName
        self.text = dto.text
        self.createdAt = dto.createdAt ?? Date()
    }
}

private struct VerifiedTickDTO: Decodable {
    let verified: Bool
    let message: String?
}

private struct SettingsDTO: Decodable {
    let notifications: Bool?
    let profileColor: String?
    let darkMode: Bool?
    let language: String?
}

private struct EmptyDTO: Decodable {}

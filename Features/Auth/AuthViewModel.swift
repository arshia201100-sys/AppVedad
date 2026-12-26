//
//  AuthViewModel.swift
//  VedadTeamApp
//

import SwiftUI
import SocketIO
import UniformTypeIdentifiers

@MainActor
final class AuthViewModel: ObservableObject {
    enum AppScreen: String, CaseIterable {
        case teamCodeLogin, profileSetup, requestSent, lobby, team, chat, userProfile, settings
    }

    // MARK: - Dependencies
    private let networkService: NetworkService
    private let router: AppRouter
    private let locale: LocaleViewModel
    private let storage = AuthStorage.shared
    private let defaults = UserDefaults.standard

    private let darkModeKey = "vedad_dark_mode"
    private let profileCacheKey = "vedad_cached_profile_override"
    private let teamProfileCachePrefix = "vedad_team_profile_override_"
    private let chatImagesCacheKey = "vedad_chat_local_images"

    // Socket.IO for real-time updates
    private var socketManager: SocketManager?
    private var socket: SocketIOClient?

    // MARK: - Navigation State
    @Published var screen: AppScreen = .teamCodeLogin
    @Published var isDarkMode: Bool = true

    // MARK: - Loading & Error
    @Published var isLoading = false
    @Published var isTeamLoading = false
    @Published var errorMessage: String?
    @Published var teamErrorMessage: String?
    @Published var connectionStatusText: String?

    // MARK: - Data
    @Published var currentUser: User?
    @Published var currentTeam: Team?
    @Published var teams: [Team] = []
    @Published var members: [User] = []
    @Published var bannedMembers: [User] = []
    @Published var pendingRequests: [User] = []
    @Published var announcements: [Announcement] = []
    @Published var ranks: [Rank] = []
    @Published var messages: [ChatMessage] = []
    @Published var localChatImageData: [String: Data] = [:]

    private var pendingTeam: Team?
    private var pendingInviteCode: String?
    private var pendingIsOwnerInvite: Bool = false
    private var activeTeamFetchTask: Task<Void, Never>?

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
        loadLocalChatImages()
    }

    deinit {
        let activeSocket = socket
        let activeManager = socketManager
        Task { @MainActor in
            activeSocket?.disconnect()
            _ = activeManager
        }
    }

    // MARK: - Session & Cache

    func restoreSession() {
        guard let token = storage.token, !token.isEmpty else {
            screen = .teamCodeLogin
            return
        }
        if let client = networkService as? APIClient {
            client.authToken = token
        }
        Task { @MainActor in
            let meOk = await fetchMe()
            if meOk, let user = currentUser {
                routeAuthenticatedUser(user, teamId: user.teamId)
            } else {
                clearSession()
                screen = .teamCodeLogin
            }
        }
    }

    private func routeAuthenticatedUser(_ user: User, teamId: String?) {
        if user.isBanned {
            errorMessage = "حساب شما در این تیم بن شده است."
            screen = .requestSent
            return
        }
        let resolvedTeam = (teamId?.isEmpty == false) ? teamId : resolvedTeamId()
        if let tid = resolvedTeam, !tid.isEmpty {
            applyCachedTeamOverride(teamId: tid)
            scheduleTeamFetch(teamId: tid)
            connectSocket(teamId: tid)
        }
        screen = .lobby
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
        defaults.removeObject(forKey: profileCacheKey)
        activeTeamFetchTask?.cancel()
        activeTeamFetchTask = nil
        disconnectSocket()
        currentUser = nil
        currentTeam = nil
        pendingTeam = nil
        pendingInviteCode = nil
        pendingIsOwnerInvite = false
        members = []
        bannedMembers = []
        pendingRequests = []
        announcements = []
        ranks = []
        messages = []
        errorMessage = nil
        teamErrorMessage = nil
        isLoading = false
        isTeamLoading = false
        screen = .teamCodeLogin
    }

    private func persistProfileOverride(for user: User) {
        let payload: [String: String] = [
            "id": user.id,
            "displayName": user.displayName,
            "bio": user.bio,
            "profileImageURL": user.profileImageURL ?? ""
        ]
        if let data = try? JSONEncoder().encode(payload) {
            defaults.set(data, forKey: profileCacheKey)
        }
    }

    private func applyCachedProfileOverride(to user: inout User) {
        guard let data = defaults.data(forKey: profileCacheKey),
              let payload = try? JSONDecoder().decode([String: String].self, from: data),
              payload["id"] == user.id else { return }

        if let name = payload["displayName"], !name.isEmpty {
            user.displayName = name
        }
        if let bio = payload["bio"] {
            user.bio = bio
        }
        if let avatar = payload["profileImageURL"], !avatar.isEmpty,
           (user.profileImageURL == nil || user.profileImageURL?.isEmpty == true) {
            user.profileImageURL = avatar
        }
    }

    private func persistTeamOverride(_ team: Team) {
        if let data = try? JSONEncoder().encode(team) {
            defaults.set(data, forKey: "\(teamProfileCachePrefix)\(team.id)")
        }
    }

    private func applyCachedTeamOverride(teamId: String) {
        guard let data = defaults.data(forKey: "\(teamProfileCachePrefix)\(teamId)"),
              let cached = try? JSONDecoder().decode(Team.self, from: data) else { return }
        if currentTeam == nil {
            currentTeam = cached
        } else {
            if !cached.name.isEmpty { currentTeam?.name = cached.name }
            if !cached.bio.isEmpty { currentTeam?.bio = cached.bio }
            if let img = cached.profileImageURL, !img.isEmpty {
                currentTeam?.profileImageURL = img
            }
        }
    }

    private func loadLocalChatImages() {
        guard let dict = defaults.dictionary(forKey: chatImagesCacheKey) as? [String: String] else { return }
        var decoded: [String: Data] = [:]
        for (k, b64) in dict {
            if let data = Data(base64Encoded: b64) {
                decoded[k] = data
            }
        }
        localChatImageData = decoded
    }

    private func saveLocalChatImage(_ data: Data, forMessageId id: String) {
        let compressed = UIImage(data: data)?.jpegData(compressionQuality: 0.72) ?? data
        localChatImageData[id] = compressed
        var dict = (defaults.dictionary(forKey: chatImagesCacheKey) as? [String: String]) ?? [:]
        dict[id] = compressed.base64EncodedString()
        if dict.count > 40 {
            let keysToDrop = Array(dict.keys.prefix(dict.count - 40))
            keysToDrop.forEach { dict.removeValue(forKey: $0) }
        }
        defaults.set(dict, forKey: chatImagesCacheKey)
    }

    // MARK: - Helpers

    private func unwrap<T>(_ response: APIResponse<T>) throws -> T {
        guard response.success, let data = response.data else {
            throw NetworkError.serverError(response.message ?? response.error ?? L10n.errorUnknown)
        }
        return data
    }

    private func describeError(_ error: Error) -> String {
        if let netError = error as? NetworkError {
            return netError.errorDescription ?? error.localizedDescription
        }
        return error.localizedDescription
    }

    private func handleError(_ error: Error) {
        errorMessage = describeError(error)
        #if DEBUG
        print("[AuthViewModel] Error: \(error)")
        #endif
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

    func enterTeamScreen() {
        teamErrorMessage = nil
        if let user = currentUser, user.isBanned {
            teamErrorMessage = "حساب شما در این تیم بن شده است."
            screen = .requestSent
            return
        }

        let resolvedId = resolvedTeamId()
        if currentTeam == nil, let teamId = resolvedId {
            currentTeam = Team(
                id: teamId,
                name: "Beat Team",
                bio: "Beat Team",
                profileImageURL: nil,
                inviteCode: "org12-ZXVedadx",
                ownerId: "",
                adminIds: [],
                memberIds: [],
                announcement: nil
            )
            applyCachedTeamOverride(teamId: teamId)
        }
        screen = .team
        if let teamId = resolvedId {
            scheduleTeamFetch(teamId: teamId)
            connectSocket(teamId: teamId)
            Task { @MainActor in
                await fetchMessages(teamId: teamId)
            }
        } else {
            teamErrorMessage = "شناسه تیم یافت نشد. دوباره وارد شوید."
        }
    }

    func resolvedTeamId() -> String? {
        if let id = currentTeam?.id, !id.isEmpty { return id }
        if let id = currentUser?.teamId, !id.isEmpty { return id }
        if let id = pendingTeam?.id, !id.isEmpty { return id }
        return nil
    }

    func scheduleTeamFetch(teamId: String) {
        activeTeamFetchTask?.cancel()
        activeTeamFetchTask = Task { @MainActor [weak self] in
            await self?.fetchTeamData(teamId: teamId)
        }
    }

    // MARK: - Auth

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

        if let team = currentTeam {
            connectSocket(teamId: team.id)
        }
        // درخواست عضویت ارسال شده؛ منتظر تایید اونر/ادمین
        screen = .requestSent
    }

    func login(username: String, password: String) async {
        let normalized = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let result = await run {
            let response: APIResponse<FlexibleAuthResult> = try await networkService.request(
                AuthEndpoint.login(username: normalized, password: password)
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

        var user = User(from: result.user)
        applyCachedProfileOverride(to: &user)
        currentUser = user

        routeAuthenticatedUser(user, teamId: user.teamId)
    }

    @discardableResult
    private func fetchMe() async -> Bool {
        do {
            let response: APIResponse<UserDTO> = try await networkService.request(AuthEndpoint.me)
            let dto = try unwrap(response)
            var user = User(from: dto)
            applyCachedProfileOverride(to: &user)
            currentUser = user
            errorMessage = nil
            return true
        } catch {
            #if DEBUG
            print("[AuthViewModel] fetchMe error: \(error)")
            #endif
            return false
        }
    }

    // MARK: - Team Data

    func fetchTeamData(teamId: String) async {
        let cleanId = teamId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanId.isEmpty else { return }

        isTeamLoading = true
        teamErrorMessage = nil
        defer { isTeamLoading = false }

        do {
            let response: APIResponse<FlexibleTeamResponse> = try await withThrowingTaskGroup(of: APIResponse<FlexibleTeamResponse>.self) { group in
                group.addTask {
                    try await self.networkService.request(TeamEndpoint.team(cleanId))
                }
                group.addTask {
                    try await Task.sleep(nanoseconds: 12_000_000_000)
                    throw NetworkError.serverError("اتصال به سرور تیم تایم‌اوت شد")
                }
                let first = try await group.next()!
                group.cancelAll()
                return first
            }

            let payload = try unwrap(response)
            guard let dto = payload.resolvedTeam else {
                throw NetworkError.serverError("اطلاعات تیم در پاسخ سرور یافت نشد")
            }

            let resolvedBio: String = {
                let value = (dto.bio ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                return value.isEmpty ? "Beat Team" : value
            }()
            let resolvedInviteCode: String = {
                let value = (dto.inviteCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                return value.isEmpty ? "org12-ZXVedadx" : value
            }()

            var updatedTeam = Team(
                id: dto.id,
                name: dto.name.isEmpty ? "Beat Team" : dto.name,
                bio: resolvedBio,
                profileImageURL: dto.profileImageUrl,
                inviteCode: resolvedInviteCode,
                ownerId: dto.ownerId ?? "",
                adminIds: dto.adminIds ?? [],
                memberIds: dto.memberIds ?? [],
                announcement: dto.announcement
            )

            if let data = defaults.data(forKey: "\(teamProfileCachePrefix)\(cleanId)"),
               let cached = try? JSONDecoder().decode(Team.self, from: data) {
                if updatedTeam.profileImageURL == nil || updatedTeam.profileImageURL?.isEmpty == true {
                    updatedTeam.profileImageURL = cached.profileImageURL
                }
                if !cached.name.isEmpty { updatedTeam.name = cached.name }
                if !cached.bio.isEmpty { updatedTeam.bio = cached.bio }
            }

            currentTeam = updatedTeam
            let allUsers = (dto.members ?? []).map { User(from: $0) }
            bannedMembers = allUsers.filter { $0.isBanned }
            members = allUsers.filter { !$0.isBanned }
            announcements = (dto.announcements ?? []).map { Announcement(from: $0) }
            ranks = members
                .filter { $0.rank != nil }
                .map { Rank(id: $0.id, title: $0.rank!, colorHex: $0.rankColorHex ?? "#FFFFFF", assignedTo: $0.id) }

            if isCurrentUserAdmin {
                await fetchPendingRequests()
            }
        } catch is CancellationError {
            // Cancelled due to newer refresh
        } catch {
            if currentTeam == nil {
                currentTeam = Team(
                    id: cleanId,
                    name: "Beat Team",
                    bio: "Beat Team",
                    profileImageURL: nil,
                    inviteCode: "org12-ZXVedadx",
                    ownerId: "",
                    adminIds: [],
                    memberIds: [],
                    announcement: nil
                )
                applyCachedTeamOverride(teamId: cleanId)
            }
            teamErrorMessage = describeError(error)
        }
    }

    func refreshTeamData() async {
        guard let teamId = resolvedTeamId() else { return }
        await fetchTeamData(teamId: teamId)
        await fetchMessages(teamId: teamId)
    }

    // MARK: - Join Requests & Banned Members

    func fetchPendingRequests() async {
        guard let teamId = resolvedTeamId() else { return }
        do {
            let response: APIResponse<[UserDTO]> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/requests", method: .get, body: nil)
            )
            let list = try unwrap(response)
            pendingRequests = list.map { User(from: $0) }
        } catch {
            // Keep existing list on transient error
        }
    }

    func approveRequest(userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let body = try? JSONSerialization.data(withJSONObject: ["userId": userId])
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/requests/approve", method: .post, body: body)
            )
            pendingRequests.removeAll { $0.id == userId }
            await fetchTeamData(teamId: teamId)
        }
    }

    func rejectRequest(userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let body = try? JSONSerialization.data(withJSONObject: ["userId": userId])
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/requests/reject", method: .post, body: body)
            )
            pendingRequests.removeAll { $0.id == userId }
        }
    }

    func fetchBannedMembers() async {
        guard let teamId = resolvedTeamId() else { return }
        do {
            let response: APIResponse<[UserDTO]> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/banned", method: .get, body: nil)
            )
            let list = try unwrap(response)
            bannedMembers = list.map { User(from: $0) }
        } catch {
            bannedMembers = members.filter { $0.isBanned }
        }
    }

    // MARK: - Moderation & Profile

    func toggleDarkMode() {
        isDarkMode.toggle()
        defaults.set(isDarkMode, forKey: darkModeKey)
    }

    func setRank(for userId: String, title: String, colorHex: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let response: APIResponse<RankUpdateDTO> = try await networkService.request(
                TeamEndpoint.setRank(teamId: teamId, userId: userId, title: title, colorHex: colorHex)
            )
            _ = try unwrap(response)
            await fetchTeamData(teamId: teamId)
        }
    }

    func setVerifiedTick(for userId: String, isVerified: Bool) async {
        guard let teamId = resolvedTeamId() else { return }
        // آپدیت فوری در UI قبل از برگشت سرور
        if let idx = members.firstIndex(where: { $0.id == userId }) {
            members[idx].isVerified = isVerified
        }
        if currentUser?.id == userId {
            currentUser?.isVerified = isVerified
        }
        _ = await run {
            let payload = try? JSONSerialization.data(withJSONObject: ["userId": userId, "isVerified": isVerified])
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/verify", method: .post, body: payload)
            )
            await fetchTeamData(teamId: teamId)
        }
    }

    func banUser(_ userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        if let idx = members.firstIndex(where: { $0.id == userId }) {
            var banned = members.remove(at: idx)
            banned.isBanned = true
            bannedMembers.append(banned)
        }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.ban(teamId: teamId, userId: userId))
            await fetchTeamData(teamId: teamId)
        }
    }

    func unbanUser(_ userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        if let idx = bannedMembers.firstIndex(where: { $0.id == userId }) {
            var restored = bannedMembers.remove(at: idx)
            restored.isBanned = false
            members.append(restored)
        }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.unban(teamId: teamId, userId: userId))
            await fetchTeamData(teamId: teamId)
        }
    }

    func togglePremium(for userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(
                TeamEndpoint.premium(teamId: teamId, userId: userId, isPremium: true)
            )
            await fetchTeamData(teamId: teamId)
        }
    }

    func makeAdmin(_ userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.makeAdmin(teamId: teamId, userId: userId))
            await fetchTeamData(teamId: teamId)
        }
    }

    func removeAdmin(_ userId: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(TeamEndpoint.removeAdmin(teamId: teamId, userId: userId))
            await fetchTeamData(teamId: teamId)
        }
    }

    func postAnnouncement(title: String, message: String) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let response: APIResponse<AnnouncementDTO> = try await networkService.request(
                TeamEndpoint.createAnnouncement(teamId: teamId, title: title, message: message)
            )
            _ = try unwrap(response)
            await fetchTeamData(teamId: teamId)
        }
    }

    func updateTeamProfile(name: String, bio: String, profileImageUrl: String? = nil) async {
        guard let teamId = resolvedTeamId() else { return }
        _ = await run {
            let payload: [String: Any] = [
                "name": name,
                "bio": bio,
                "profileImageUrl": profileImageUrl ?? currentTeam?.profileImageURL ?? ""
            ]
            let body = try? JSONSerialization.data(withJSONObject: payload)
            let response: APIResponse<FlexibleTeamResponse> = try await networkService.request(
                DynamicEndpoint(path: "/api/teams/\(teamId)/profile", method: .put, body: body)
            )
            let res = try unwrap(response)
            let updated = Team(
                id: teamId,
                name: res.resolvedTeam?.name ?? name,
                bio: res.resolvedTeam?.bio ?? bio,
                profileImageURL: res.resolvedTeam?.profileImageUrl ?? profileImageUrl ?? currentTeam?.profileImageURL,
                inviteCode: currentTeam?.inviteCode ?? "org12-ZXVedadx",
                ownerId: currentTeam?.ownerId ?? "",
                adminIds: currentTeam?.adminIds ?? [],
                memberIds: currentTeam?.memberIds ?? [],
                announcement: currentTeam?.announcement
            )
            currentTeam = updated
            persistTeamOverride(updated)
        }
    }

    func uploadTeamAvatar(imageData: Data, contentType: UTType? = nil) async {
        guard let teamId = resolvedTeamId(), let client = networkService as? APIClient else { return }
        let ext = contentType?.preferredFilenameExtension ?? "jpg"
        let mime = contentType?.preferredMIMEType ?? "image/jpeg"
        _ = await run {
            let response: APIResponse<FlexibleTeamResponse> = try await client.upload(
                DynamicEndpoint(path: "/api/teams/\(teamId)/avatar", method: .post, body: nil),
                fileData: imageData,
                fileName: "team-avatar.\(ext)",
                mimeType: mime
            )
            let res = try unwrap(response)
            if var team = currentTeam {
                team.profileImageURL = res.resolvedTeam?.profileImageUrl ?? team.profileImageURL
                currentTeam = team
                persistTeamOverride(team)
            }
        }
    }

    func updateProfile(displayName: String? = nil, bio: String? = nil, profileImageUrl: String? = nil) async {
        let prevAvatar = currentUser?.profileImageURL
        let result = await run {
            let response: APIResponse<UserDTO> = try await networkService.request(
                UserEndpoint.updateProfile(displayName: displayName, bio: bio, profileImageUrl: profileImageUrl)
            )
            return try unwrap(response)
        }
        guard let dto = result else { return }

        var updated = User(from: dto)
        if let displayName, !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            updated.displayName = displayName
        }
        if let bio {
            updated.bio = bio
        }
        if updated.profileImageURL == nil || updated.profileImageURL?.isEmpty == true {
            updated.profileImageURL = profileImageUrl ?? prevAvatar
        }
        currentUser = updated
        persistProfileOverride(for: updated)
        if let idx = members.firstIndex(where: { $0.id == updated.id }) {
            members[idx] = updated
        }
    }

    func uploadAvatar(imageData: Data, contentType: UTType? = nil) async {
        guard let client = networkService as? APIClient else { return }
        let ext = contentType?.preferredFilenameExtension ?? "jpg"
        let mime = contentType?.preferredMIMEType ?? "image/jpeg"

        let result = await run {
            let response: APIResponse<AvatarUploadDTO> = try await client.upload(
                AvatarUploadEndpoint(),
                fileData: imageData,
                fileName: "avatar.\(ext)",
                mimeType: mime
            )
            return try unwrap(response)
        }
        guard let dto = result else { return }

        var updated = User(from: dto.user)
        if updated.profileImageURL == nil || updated.profileImageURL?.isEmpty == true {
            updated.profileImageURL = dto.profileImageUrl ?? currentUser?.profileImageURL
        }
        currentUser = updated
        persistProfileOverride(for: updated)

        if let teamId = resolvedTeamId() {
            await fetchTeamData(teamId: teamId)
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

    // MARK: - Chat (Telegram-style text + photo)

    func fetchMessages(teamId: String, limit: Int = 80) async {
        do {
            let response: APIResponse<MessagesDTO> = try await networkService.request(
                ChatEndpoint.messages(teamId: teamId, limit: limit, before: nil)
            )
            let dto = try unwrap(response)
            messages = dto.messages.map { ChatMessage(from: $0) }
        } catch {
            // Keep current messages on transient error
        }
    }

    func sendMessage(_ text: String) async {
        guard let teamId = resolvedTeamId() else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let tempId = "local-\(UUID().uuidString)"
        let optimistic = ChatMessage(
            id: tempId,
            teamId: teamId,
            senderId: currentUser?.id ?? storage.userId ?? "",
            senderName: currentUser?.displayName ?? storage.username ?? "Me",
            text: trimmed,
            createdAt: Date()
        )
        messages.append(optimistic)

        if socket?.status == .connected {
            socket?.emit("send-message", ["teamId": teamId, "text": trimmed])
        } else {
            do {
                let response: APIResponse<ChatMessageDTO> = try await networkService.request(
                    ChatEndpoint.sendMessage(teamId: teamId, text: trimmed)
                )
                _ = try unwrap(response)
                await fetchMessages(teamId: teamId)
            } catch {
                handleError(error)
            }
        }
    }

    func sendPhotoMessage(imageData: Data, caption: String, contentType: UTType? = .jpeg) async {
        guard let teamId = resolvedTeamId() else { return }
        let trimmedCaption = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        let tempId = "photo-\(UUID().uuidString)"
        let displayText = trimmedCaption.isEmpty ? "📷 Photo" : trimmedCaption

        saveLocalChatImage(imageData, forMessageId: tempId)

        let optimistic = ChatMessage(
            id: tempId,
            teamId: teamId,
            senderId: currentUser?.id ?? storage.userId ?? "",
            senderName: currentUser?.displayName ?? storage.username ?? "Me",
            text: displayText,
            createdAt: Date()
        )
        messages.append(optimistic)

        if let client = networkService as? APIClient {
            let ext = contentType?.preferredFilenameExtension ?? "jpg"
            let mime = contentType?.preferredMIMEType ?? "image/jpeg"
            do {
                let response: APIResponse<ChatMessageDTO> = try await client.upload(
                    DynamicEndpoint(path: "/api/teams/\(teamId)/messages/photo", method: .post, body: nil),
                    fileData: imageData,
                    fileName: "chat-\(tempId).\(ext)",
                    mimeType: mime
                )
                let saved = try unwrap(response)
                if let localImg = localChatImageData.removeValue(forKey: tempId) {
                    saveLocalChatImage(localImg, forMessageId: saved.id)
                }
                if !trimmedCaption.isEmpty {
                    await sendMessage(trimmedCaption)
                } else {
                    await fetchMessages(teamId: teamId)
                }
                return
            } catch {
                // Fallback به سوکت/متن اگر روت آپلود عکس روی سرور فعال نباشد
            }
        }

        if socket?.status == .connected {
            let b64 = (UIImage(data: imageData)?.jpegData(compressionQuality: 0.65) ?? imageData).base64EncodedString()
            socket?.emit("send-message", [
                "teamId": teamId,
                "text": displayText,
                "imageBase64": b64
            ])
        } else {
            await sendMessage(displayText)
        }
    }

    func deleteAnnouncement(_ id: String) async {
        guard resolvedTeamId() != nil else { return }
        _ = await run {
            let _: APIResponse<EmptyDTO> = try await networkService.request(AnnouncementEndpoint.delete(id))
            await refreshTeamData()
        }
    }

    func connectSocket(teamId: String) {
        disconnectSocket()
        guard let url = URL(string: APIConfig.baseURL) else { return }

        var config: SocketIOClientConfiguration = [.log(false), .compress, .reconnects(true), .reconnectWait(1)]
        if let token = storage.token {
            config.insert(.extraHeaders(["Authorization": "Bearer \(token)"]))
        }
        socketManager = SocketManager(socketURL: url, config: config)
        socket = socketManager?.defaultSocket

        socket?.on(clientEvent: .connect) { [weak self] _, _ in
            Task { @MainActor in
                self?.connectionStatusText = "Live"
                self?.socket?.emit("join-team", teamId)
            }
        }
        socket?.on("new-message") { [weak self] data, _ in
            guard let dict = data.first as? [String: Any],
                  let id = dict["id"] as? String,
                  let text = dict["text"] as? String else { return }
            let msg = ChatMessage(
                id: id,
                teamId: dict["teamId"] as? String ?? teamId,
                senderId: dict["senderId"] as? String ?? "",
                senderName: dict["senderName"] as? String ?? "",
                text: text,
                createdAt: Self.date(from: dict["createdAt"])
            )
            Task { @MainActor in
                guard let self else { return }
                if let b64 = dict["imageBase64"] as? String, let imgData = Data(base64Encoded: b64) {
                    self.saveLocalChatImage(imgData, forMessageId: id)
                }
                if !self.messages.contains(where: { $0.id == id }) {
                    self.messages.append(msg)
                }
            }
        }
        socket?.on("team-updated") { [weak self] _, _ in
            Task { @MainActor in
                await self?.fetchTeamData(teamId: teamId)
            }
        }
        socket?.on("requests-updated") { [weak self] _, _ in
            Task { @MainActor in
                await self?.fetchPendingRequests()
            }
        }
        socket?.connect()
    }

    func disconnectSocket() {
        socket?.disconnect()
        socket = nil
        socketManager = nil
        connectionStatusText = nil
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

    var isCurrentUserAdmin: Bool {
        guard let user = currentUser else { return false }
        if user.role == .superAdmin || user.role == .admin { return true }
        if let team = currentTeam, team.adminIds.contains(user.id) { return true }
        return false
    }

    var isSuperAdmin: Bool {
        currentUser?.role == .superAdmin || currentUser?.username.lowercased() == "tikce"
    }

    func logout() { clearSession() }
}

// MARK: - DTOs & Endpoints

private struct DynamicEndpoint: Endpoint {
    let path: String
    let method: HTTPMethod
    var headers: [String: String]? { nil }
    var queryItems: [URLQueryItem]? { nil }
    let body: Data?
}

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
    var resolvedToken: String? { token ?? accessToken }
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

        let normalizedRole = (dto.role ?? "member")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "-", with: "_")
        if let exact = UserRole(rawValue: normalizedRole) {
            self.role = exact
        } else if normalizedRole.contains("super") || normalizedRole.contains("owner") {
            self.role = .superAdmin
        } else if normalizedRole.contains("admin") {
            self.role = .admin
        } else {
            self.role = .member
        }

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

private struct FlexibleTeamResponse: Decodable {
    let id: String?
    let name: String?
    let bio: String?
    let profileImageUrl: String?
    let inviteCode: String?
    let ownerId: String?
    let adminIds: [String]?
    let memberIds: [String]?
    let announcement: String?
    let members: [UserDTO]?
    let announcements: [AnnouncementDTO]?
    let team: TeamDTO?

    var resolvedTeam: TeamDTO? {
        if let team { return team }
        guard let id, !id.isEmpty else { return nil }
        return TeamDTO(
            id: id,
            name: name ?? "Beat Team",
            bio: bio,
            profileImageUrl: profileImageUrl,
            inviteCode: inviteCode,
            ownerId: ownerId,
            adminIds: adminIds,
            memberIds: memberIds,
            announcement: announcement,
            members: members,
            announcements: announcements
        )
    }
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

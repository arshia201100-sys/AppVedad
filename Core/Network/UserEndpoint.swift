//
//  UserEndpoint.swift
//  VedadTeamApp
//

import Foundation

enum UserEndpoint: Endpoint {
    case profile
    case updateProfile(displayName: String?, bio: String?, profileImageUrl: String?)
    case changePassword(currentPassword: String, newPassword: String)
    case requestVerifiedTick
    case settings
    case updateSettings(notifications: Bool, profileColor: String, darkMode: Bool, language: String)

    var path: String {
        switch self {
        case .profile, .updateProfile: return "/api/users/me"
        case .changePassword: return "/api/users/change-password"
        case .requestVerifiedTick: return "/api/users/request-verified-tick"
        case .settings, .updateSettings: return "/api/users/settings"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .profile, .settings: return .get
        case .updateProfile: return .put
        default: return .post
        }
    }

    var body: Data? {
        switch self {
        case .updateProfile(let displayName, let bio, let profileImageUrl):
            var dict: [String: Any] = [:]
            if let displayName { dict["displayName"] = displayName }
            if let bio { dict["bio"] = bio }
            if let profileImageUrl { dict["profileImageUrl"] = profileImageUrl }
            return try? JSONSerialization.data(withJSONObject: dict)
        case .changePassword(let currentPassword, let newPassword):
            return try? JSONSerialization.data(withJSONObject: [
                "currentPassword": currentPassword,
                "newPassword": newPassword,
            ])
        case .requestVerifiedTick:
            return nil
        case .updateSettings(let notifications, let profileColor, let darkMode, let language):
            return try? JSONSerialization.data(withJSONObject: [
                "notifications": notifications,
                "profileColor": profileColor,
                "darkMode": darkMode,
                "language": language,
            ])
        default:
            return nil
        }
    }
}

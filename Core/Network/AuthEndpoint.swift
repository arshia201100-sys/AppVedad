//
//  AuthEndpoint.swift
//  VedadTeamApp
//

import Foundation

enum AuthEndpoint: Endpoint {
    case validateTeamCode(String)
    case setupProfile(displayName: String, username: String, bio: String, teamId: String, password: String)
    case login(username: String, password: String)
    case me

    var path: String {
        switch self {
        case .validateTeamCode: return "/api/auth/team-code/validate"
        case .setupProfile: return "/api/auth/profile-setup"
        case .login: return "/api/auth/login"
        case .me: return "/api/auth/me"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .validateTeamCode, .setupProfile, .login: return .post
        case .me: return .get
        }
    }

    var body: Data? {
        let encoder = JSONEncoder()
        switch self {
        case .validateTeamCode(let code):
            return try? encoder.encode(["code": code])
        case .setupProfile(let displayName, let username, let bio, let teamId, let password):
            return try? encoder.encode([
                "displayName": displayName,
                "username": username,
                "bio": bio,
                "teamId": teamId,
                "password": password,
            ])
        case .login(let username, let password):
            return try? encoder.encode(["username": username, "password": password])
        case .me: return nil
        }
    }
}

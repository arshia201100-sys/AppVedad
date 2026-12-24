//
//  TeamEndpoint.swift
//  VedadTeamApp
//

import Foundation

enum TeamEndpoint: Endpoint {
    case team(String)
    case members(String)
    case announcements(String)
    case createAnnouncement(teamId: String, title: String, message: String)
    case ranks(String)
    case setRank(teamId: String, userId: String, title: String, colorHex: String?)
    case ban(teamId: String, userId: String)
    case unban(teamId: String, userId: String)
    case premium(teamId: String, userId: String, isPremium: Bool)
    case makeAdmin(teamId: String, userId: String)
    case removeAdmin(teamId: String, userId: String)

    var path: String {
        switch self {
        case .team(let id): return "/api/teams/\(id)"
        case .members(let id): return "/api/teams/\(id)/members"
        case .announcements(let id): return "/api/teams/\(id)/announcements"
        case .createAnnouncement(let id, _, _): return "/api/teams/\(id)/announcements"
        case .ranks(let id): return "/api/teams/\(id)/ranks"
        case .setRank(let id, _, _, _): return "/api/teams/\(id)/ranks"
        case .ban(let id, _): return "/api/teams/\(id)/ban"
        case .unban(let id, _): return "/api/teams/\(id)/unban"
        case .premium(let id, _, _): return "/api/teams/\(id)/premium"
        case .makeAdmin(let id, _): return "/api/teams/\(id)/make-admin"
        case .removeAdmin(let id, _): return "/api/teams/\(id)/remove-admin"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .team, .members, .announcements, .ranks: return .get
        default: return .post
        }
    }

    var body: Data? {
        switch self {
        case .createAnnouncement(_, let title, let message):
            return try? JSONSerialization.data(withJSONObject: ["title": title, "message": message])
        case .setRank(_, let userId, let title, let colorHex):
            var dict: [String: Any] = ["userId": userId, "title": title]
            if let colorHex { dict["colorHex"] = colorHex }
            return try? JSONSerialization.data(withJSONObject: dict)
        case .ban(_, let userId), .unban(_, let userId):
            return try? JSONSerialization.data(withJSONObject: ["userId": userId])
        case .premium(_, let userId, let isPremium):
            return try? JSONSerialization.data(withJSONObject: ["userId": userId, "isPremium": isPremium])
        case .makeAdmin(_, let userId), .removeAdmin(_, let userId):
            return try? JSONSerialization.data(withJSONObject: ["userId": userId])
        default:
            return nil
        }
    }
}

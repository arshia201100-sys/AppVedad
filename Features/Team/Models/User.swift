//
//  User.swift
//  VedadTeamApp
//

import Foundation

enum UserRole: String, Codable, CaseIterable, Sendable {
    case member = "member"
    case admin = "admin"
    case superAdmin = "superAdmin"
}

struct User: Identifiable, Codable, Sendable, Equatable {
    var id: String
    var username: String
    var displayName: String
    var bio: String
    var profileImageURL: String?
    var teamId: String?
    var rank: String?
    var rankColorHex: String?
    var role: UserRole = .member
    var isBanned: Bool = false
    var isPremium: Bool = false
    var isVerified: Bool = false
    var password: String?
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, username, displayName, bio, profileImageURL, teamId, rank, rankColorHex, role, isBanned, isPremium, isVerified, password, createdAt
    }
}

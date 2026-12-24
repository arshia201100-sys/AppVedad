//
//  Team.swift
//  VedadTeamApp
//

import Foundation

struct Team: Identifiable, Codable, Sendable, Equatable {
    var id: String
    var name: String
    var bio: String
    var profileImageURL: String?
    var inviteCode: String
    var ownerId: String
    var adminIds: [String] = []
    var memberIds: [String] = []
    var announcement: String?
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, name, bio, profileImageURL, inviteCode, ownerId, adminIds, memberIds, announcement, createdAt
    }
}

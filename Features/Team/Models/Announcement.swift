//
//  Announcement.swift
//  VedadTeamApp
//

import Foundation

struct Announcement: Identifiable, Codable, Sendable, Equatable {
    var id: String
    var teamId: String
    var title: String
    var message: String
    var postedBy: String
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, teamId, title, message, postedBy, createdAt
    }
}

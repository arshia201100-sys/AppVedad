//
//  ChatMessage.swift
//  VedadTeamApp
//

import Foundation

struct ChatMessage: Identifiable, Codable, Sendable, Equatable {
    var id: String
    var teamId: String
    var senderId: String
    var senderName: String
    var text: String
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, teamId, senderId, senderName, text, createdAt
    }
}

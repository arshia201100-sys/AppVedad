//
//  Rank.swift
//  VedadTeamApp
//

import Foundation

struct Rank: Identifiable, Codable, Sendable, Equatable {
    var id: String
    var title: String
    var colorHex: String
    var assignedTo: String

    enum CodingKeys: String, CodingKey {
        case id, title, colorHex, assignedTo
    }
}

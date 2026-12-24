//
//  AnnouncementEndpoint.swift
//  VedadTeamApp
//

import Foundation

enum AnnouncementEndpoint: Endpoint {
    case delete(String)

    var path: String {
        switch self {
        case .delete(let id): return "/api/announcements/\(id)"
        }
    }

    var method: HTTPMethod {
        .delete
    }
}

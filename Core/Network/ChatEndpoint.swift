//
//  ChatEndpoint.swift
//  VedadTeamApp
//

import Foundation

enum ChatEndpoint: Endpoint {
    case messages(teamId: String, limit: Int, before: String?)
    case sendMessage(teamId: String, text: String)

    var path: String {
        switch self {
        case .messages(let teamId, _, _): return "/api/chat/teams/\(teamId)/messages"
        case .sendMessage(let teamId, _): return "/api/chat/teams/\(teamId)/messages"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .messages: return .get
        case .sendMessage: return .post
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .messages(_, let limit, let before):
            var items: [URLQueryItem] = [URLQueryItem(name: "limit", value: "\(limit)")]
            if let before { items.append(URLQueryItem(name: "before", value: before)) }
            return items
        case .sendMessage: return nil
        }
    }

    var body: Data? {
        switch self {
        case .sendMessage(_, let text):
            return try? JSONEncoder().encode(["text": text])
        case .messages: return nil
        }
    }
}

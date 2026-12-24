//
//  NetworkError.swift
//  VedadTeamApp
//

import Foundation

enum NetworkError: Error, LocalizedError, Equatable {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse
    case statusCode(Int)
    case decodingError(Error)
    case unauthorized
    case forbidden
    case notFound
    case serverError(String)
    case unknown

    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.invalidResponse, .invalidResponse),
             (.unauthorized, .unauthorized),
             (.forbidden, .forbidden),
             (.notFound, .notFound),
             (.unknown, .unknown):
            return true
        case (.statusCode(let a), .statusCode(let b)):
            return a == b
        case (.serverError(let a), .serverError(let b)):
            return a == b
        case (.requestFailed(let a), .requestFailed(let b)):
            return (a as NSError).domain == (b as NSError).domain && (a as NSError).code == (b as NSError).code
        case (.decodingError(let a), .decodingError(let b)):
            return (a as NSError).domain == (b as NSError).domain && (a as NSError).code == (b as NSError).code
        default:
            return false
        }
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL: return L10n.errorInvalidURL
        case .requestFailed(let error): return error.localizedDescription
        case .invalidResponse: return L10n.errorInvalidResponse
        case .statusCode(let code): return "Status code: \(code)"
        case .decodingError(let error): return error.localizedDescription
        case .unauthorized: return L10n.errorUnauthorized
        case .forbidden: return L10n.errorForbidden
        case .notFound: return L10n.errorNotFound
        case .serverError(let message): return message
        case .unknown: return L10n.errorUnknown
        }
    }
}

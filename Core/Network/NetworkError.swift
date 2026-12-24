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

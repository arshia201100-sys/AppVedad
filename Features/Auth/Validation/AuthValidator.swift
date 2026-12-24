//
//  AuthValidator.swift
//  VedadTeamApp
//

import Foundation

enum AuthValidationError: LocalizedError {
    case emptyTeamCode
    case emptyDisplayName
    case emptyUsername
    case invalidUsername
    case passwordTooShort

    var errorDescription: String? {
        switch self {
        case .emptyTeamCode: return L10n.validationEmptyTeamCode
        case .emptyDisplayName: return L10n.validationEmptyDisplayName
        case .emptyUsername: return L10n.validationEmptyUsername
        case .invalidUsername: return L10n.validationEmptyUsername
        case .passwordTooShort: return L10n.validationPasswordTooShort
        }
    }
}

struct AuthValidator {
    static func validateTeamCode(_ code: String) throws {
        guard !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AuthValidationError.emptyTeamCode
        }
    }

    static func validateDisplayName(_ name: String) throws {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AuthValidationError.emptyDisplayName
        }
    }

    static func validateUsername(_ username: String) throws {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw AuthValidationError.emptyUsername
        }
        guard trimmed.range(of: #"^[a-zA-Z0-9_]{3,30}$"#, options: .regularExpression) != nil else {
            throw AuthValidationError.invalidUsername
        }
    }

    static func validatePassword(_ password: String) throws {
        guard password.count >= 6 else {
            throw AuthValidationError.passwordTooShort
        }
    }
}

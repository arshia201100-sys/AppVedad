//
//  AuthStorage.swift
//  VedadTeamApp
//
//  Persistent auth session (token + user id) in UserDefaults.
//

import Foundation

final class AuthStorage {
    static let shared = AuthStorage()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let token = "vedad_auth_token"
        static let userId = "vedad_user_id"
        static let username = "vedad_username"
    }

    var token: String? {
        get { defaults.string(forKey: Keys.token) }
        set { defaults.set(newValue, forKey: Keys.token) }
    }

    var userId: String? {
        get { defaults.string(forKey: Keys.userId) }
        set { defaults.set(newValue, forKey: Keys.userId) }
    }

    var username: String? {
        get { defaults.string(forKey: Keys.username) }
        set { defaults.set(newValue, forKey: Keys.username) }
    }

    func clear() {
        token = nil
        userId = nil
        username = nil
    }
}

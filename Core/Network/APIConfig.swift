//
//  APIConfig.swift
//  VedadTeamApp
//

import Foundation

enum APIConfig {
    /// آدرس پایه بک‌اند روی VPS (HTTP روی پورت ۵۰۰۰).
    /// در Info.plist حتماً NSAppTransportSecurity -> NSAllowsArbitraryLoads = YES باشد.
    static var baseURL: String = "http://65.109.195.140:5000"
}

//
//  APIConfig.swift
//  VedadTeamApp
//
//  Backend configuration. Set baseURL to your VPS endpoint before building.
//  Example: https://api.vedadteam.app  or  http://<VPS-IP>:5000
//

import Foundation

enum APIConfig {
    /// URL پایه بک‌اند روی VPS.
    /// نکته: بک‌اند روی HTTP (نه HTTPS) پورت ۵۰۰۰ اجرا می‌شود؛
    /// در Info.plist حتماً NSAppTransportSecurity -> NSAllowsArbitraryLoads = YES باشد.
    static var baseURL: String = "http://65.109.195.140:5000"
}

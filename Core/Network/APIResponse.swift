//
//  APIResponse.swift
//  VedadTeamApp
//
//  Generic envelope for all backend responses:
//  { "success": true, "data": {...}, "message": "...", "error": "..." }
//

import Foundation

struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let message: String?
    let error: String?
}

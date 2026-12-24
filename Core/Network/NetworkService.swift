//
//  NetworkService.swift
//  VedadTeamApp
//
//  Network service abstraction. Conformed by APIClient (real) and MockAPIClient (dev).
//

import Foundation

protocol NetworkService {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    func upload<T: Decodable>(_ endpoint: Endpoint, fileData: Data, fileName: String, mimeType: String) async throws -> T
}

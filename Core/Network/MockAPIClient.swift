//
//  MockAPIClient.swift
//  VedadTeamApp
//
//  Mock implementation for development. Replace with APIClient when backend is ready.
//

import Foundation

actor MockAPIClient: NetworkService {
    private let delay: UInt64 = 600_000_000 // 0.6s simulated network latency

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        try await Task.sleep(nanoseconds: delay)
        throw NetworkError.unknown
    }

    func upload<T: Decodable>(_ endpoint: Endpoint, fileData: Data, fileName: String, mimeType: String) async throws -> T {
        try await Task.sleep(nanoseconds: delay)
        throw NetworkError.unknown
    }
}

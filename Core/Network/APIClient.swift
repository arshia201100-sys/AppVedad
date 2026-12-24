//
//  APIClient.swift
//  VedadTeamApp
//

import Foundation

actor APIClient: NetworkService {
    private let session: URLSession
    private let baseURL: String
    private let decoder: JSONDecoder
    /// nonisolated(unsafe) so AuthViewModel (@MainActor) can set the token before requests;
    /// reads happen only inside this actor's `request` method.
    nonisolated(unsafe) var authToken: String?

    init(baseURL: String, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        guard var components = URLComponents(string: baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        components.queryItems = endpoint.queryItems

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = endpoint.body
        request.timeoutInterval = 30

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError(error)
            }
        case 401: throw NetworkError.unauthorized
        case 403: throw NetworkError.forbidden
        case 404: throw NetworkError.notFound
        case 500...599: throw NetworkError.serverError(L10n.errorServerError)
        default: throw NetworkError.statusCode(httpResponse.statusCode)
        }
    }

    func upload<T: Decodable>(_ endpoint: Endpoint, fileData: Data, fileName: String, mimeType: String) async throws -> T {
        // Multipart upload ready for profile photos when backend exists
        throw NetworkError.unknown
    }
}

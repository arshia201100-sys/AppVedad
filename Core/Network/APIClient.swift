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

    struct ConnectionDiagnostics: Sendable {
        let baseURL: String
        let healthStatus: Int?
        let validateStatus: Int?
        let rawBody: String
        let errorDescription: String?
    }

    init(baseURL: String, session: URLSession = .shared) {
        let trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        self.baseURL = trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let normalizedPath = endpoint.path.hasPrefix("/") ? endpoint.path : "/\(endpoint.path)"
        guard var components = URLComponents(string: baseURL + normalizedPath) else {
            throw NetworkError.invalidURL
        }
        components.queryItems = endpoint.queryItems

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        if request.value(forHTTPHeaderField: "Content-Type") == nil && endpoint.body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = endpoint.body
        request.timeoutInterval = 30

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            #if DEBUG
            print("[APIClient] Transport error for \(url.absoluteString): \(error)")
            #endif
            throw error
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                #if DEBUG
                let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"
                print("[APIClient] Decode failed for \(url.absoluteString): \(error)\nRaw: \(raw)")
                #endif
                throw NetworkError.decodingError(error)
            }
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            if let serverError = decodeServerError(from: data) {
                #if DEBUG
                print("[APIClient] 404 \(url.absoluteString): \(serverError.error ?? "-") - \(serverError.message ?? "-")")
                #endif
                throw NetworkError.serverError(serverError.message ?? serverError.error ?? "Not found")
            }
            throw NetworkError.notFound
        case 500...599:
            let msg = decodeServerError(from: data)?.message ?? L10n.errorServerError
            throw NetworkError.serverError(msg)
        default:
            let msg = decodeServerError(from: data)?.message
            if let msg, !msg.isEmpty {
                throw NetworkError.serverError(msg)
            }
            throw NetworkError.statusCode(httpResponse.statusCode)
        }
    }

    func upload<T: Decodable>(_ endpoint: Endpoint, fileData: Data, fileName: String, mimeType: String) async throws -> T {
        throw NetworkError.unknown
    }

    func diagnoseConnection(testCode: String = "VEDAD-OWNER-2026") async -> ConnectionDiagnostics {
        var healthCode: Int?
        var bodyPreview = ""

        if let healthURL = URL(string: "\(baseURL)/health") {
            do {
                let (data, resp) = try await session.data(from: healthURL)
                healthCode = (resp as? HTTPURLResponse)?.statusCode
                bodyPreview = String(data: data, encoding: .utf8) ?? ""
            } catch {
                return ConnectionDiagnostics(
                    baseURL: baseURL,
                    healthStatus: nil,
                    validateStatus: nil,
                    rawBody: "",
                    errorDescription: "Health failed: \(error.localizedDescription)"
                )
            }
        }

        guard let validateURL = URL(string: "\(baseURL)/api/auth/team-code/validate") else {
            return ConnectionDiagnostics(
                baseURL: baseURL,
                healthStatus: healthCode,
                validateStatus: nil,
                rawBody: bodyPreview,
                errorDescription: "Invalid validate URL"
            )
        }

        var req = URLRequest(url: validateURL)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 15
        req.httpBody = try? JSONSerialization.data(withJSONObject: ["code": testCode])

        do {
            let (data, resp) = try await session.data(for: req)
            let validateCode = (resp as? HTTPURLResponse)?.statusCode
            let text = String(data: data, encoding: .utf8) ?? "<non-utf8>"
            return ConnectionDiagnostics(
                baseURL: baseURL,
                healthStatus: healthCode,
                validateStatus: validateCode,
                rawBody: String(text.prefix(400)),
                errorDescription: nil
            )
        } catch {
            return ConnectionDiagnostics(
                baseURL: baseURL,
                healthStatus: healthCode,
                validateStatus: nil,
                rawBody: bodyPreview,
                errorDescription: "Validate failed: \(error.localizedDescription)"
            )
        }
    }

    private struct ServerErrorPayload: Decodable {
        let success: Bool?
        let error: String?
        let message: String?
    }

    private func decodeServerError(from data: Data) -> ServerErrorPayload? {
        try? JSONDecoder().decode(ServerErrorPayload.self, from: data)
    }
}

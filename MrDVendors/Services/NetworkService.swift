//
//  NetworkService.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

final class NetworkService {
    
    private let session: URLSession
    private let tokenProvider: () -> String?
    
    init(session: URLSession = .shared, tokenProvider: @escaping () -> String? = { nil }) {
        self.session = session
        self.tokenProvider = tokenProvider
    }
    
    func loadVendors(from endpoint: URL) async throws -> [Vendor] {
        var request = URLRequest(url: endpoint)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let presentedToken = tokenProvider()
        if endpoint.scheme == "https", let presentedToken, !presentedToken.isEmpty {
            request.setValue("Bearer \(presentedToken)", forHTTPHeaderField: "Authorization")
        }
        
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw APIError.networkUnavailable
        }
        
        if let httpResponse = response as? HTTPURLResponse {
            switch httpResponse.statusCode {
            case 200..<300: break
            case 401: throw APIError.unauthorized
            case 403: throw APIError.forbidden
            case 404: throw APIError.notFound
            default: throw APIError.server(statusCode: httpResponse.statusCode)
            }
            return try decode([Vendor].self, from: data)
        }
        
        let demoResponse = try decode(DemoVendorsResponse.self, from: data)
        if demoResponse.requiresToken, presentedToken != demoResponse.validToken {
            throw APIError.unauthorized
        }
        return demoResponse.vendors
    }
    
    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
}

private struct DemoVendorsResponse: Decodable {
    
    let requiresToken: Bool
    let validToken: String?
    let vendors: [Vendor]
}

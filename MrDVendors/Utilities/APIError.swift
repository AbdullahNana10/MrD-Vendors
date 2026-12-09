//
//  APIError.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

enum APIError: LocalizedError, Equatable {
    
    case unauthorized
    case forbidden
    case notFound
    case server(statusCode: Int)
    case decodingFailed
    case networkUnavailable
    case missingGoogleAPIKey
    case placesSearchFailed
    
    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return NSLocalizedString("error_unauthorized", comment: "")
        case .forbidden:
            return NSLocalizedString("error_forbidden", comment: "")
        case .notFound:
            return NSLocalizedString("error_not_found", comment: "")
        case .server:
            return NSLocalizedString("error_server", comment: "")
        case .decodingFailed:
            return NSLocalizedString("error_decoding_failed", comment: "")
        case .networkUnavailable:
            return NSLocalizedString("error_network_unavailable", comment: "")
        case .missingGoogleAPIKey:
            return NSLocalizedString("error_missing_google_api_key", comment: "")
        case .placesSearchFailed:
            return NSLocalizedString("error_places_search_failed", comment: "")
        }
    }
}

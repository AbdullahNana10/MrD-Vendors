//
//  PlacesService.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation
import GooglePlacesSwift

protocol PlacesService {
    func searchPlaces(query: String) async throws -> [Place]
}

@MainActor
final class GooglePlacesService: PlacesService {
    
    private let isConfigured: Bool
    
    init(isConfigured: Bool) {
        self.isConfigured = isConfigured
    }
    
    func searchPlaces(query: String) async throws -> [Place] {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        guard isConfigured else { throw APIError.missingGoogleAPIKey }
        
        let suggestions: [AutocompleteSuggestion]
        let request = AutocompleteRequest(query: query, sessionToken: AutocompleteSessionToken())
        switch await PlacesClient.shared.fetchAutocompleteSuggestions(with: request) {
        case .success(let result): suggestions = result
        case .failure: throw APIError.placesSearchFailed
        }
        
        var places: [Place] = []
        for suggestion in suggestions {
            guard case .place(let placeSuggestion) = suggestion else { continue }
            if let place = await fetchPlace(id: placeSuggestion.placeID) {
                places.append(place)
            }
        }
        return places
    }
    
    private func fetchPlace(id: String) async -> Place? {
        let request = FetchPlaceRequest(placeID: id,
                                        placeProperties: [.placeID, .displayName, .formattedAddress, .coordinate])
        switch await PlacesClient.shared.fetchPlace(with: request) {
        case .success(let sdkPlace):
            guard let placeID = sdkPlace.placeID else { return nil }
            let hasCoordinate = sdkPlace.location.latitude != 0 || sdkPlace.location.longitude != 0
            return Place(id: placeID,
                         name: sdkPlace.displayName ?? NSLocalizedString("place_unknown_name", comment: ""),
                         address: sdkPlace.formattedAddress ?? "",
                         latitude: hasCoordinate ? sdkPlace.location.latitude : nil,
                         longitude: hasCoordinate ? sdkPlace.location.longitude : nil)
        case .failure:
            return nil
        }
    }
}

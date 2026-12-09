//
//  PlaceSearchViewModel.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

@MainActor
final class PlaceSearchViewModel: ObservableObject {
    
    @Published var query = ""
    @Published private(set) var results: [Place] = []
    @Published private(set) var isSearching = false
    @Published private(set) var errorMessage: String?
    
    private let placesService: PlacesService
    
    init(placesService: PlacesService) {
        self.placesService = placesService
    }
    
    func search() async {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            results = []
            errorMessage = nil
            return
        }
        isSearching = true
        errorMessage = nil
        defer { isSearching = false }
        do {
            results = try await placesService.searchPlaces(query: query)
        } catch is CancellationError {
            results = []
        } catch let error as APIError {
            results = []
            errorMessage = error.errorDescription
        } catch {
            results = []
            errorMessage = APIError.placesSearchFailed.errorDescription
        }
    }
}

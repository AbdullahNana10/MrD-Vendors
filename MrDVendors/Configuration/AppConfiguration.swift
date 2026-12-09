//
//  AppConfiguration.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation
import GoogleMaps
import GooglePlacesSwift

struct AppConfiguration {
    
    let googleMapsAPIKey: String?
    
    var hasGoogleAPIKey: Bool {
        guard let googleMapsAPIKey else { return false }
        let key = googleMapsAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        return !key.isEmpty && key != "$(GOOGLE_MAPS_API_KEY)"
    }
    
    var vendorsEndpoint: URL {
        Bundle.main.url(forResource: "vendors", withExtension: "json")!
    }
    
    @MainActor
    func configureGoogleServices() {
        guard hasGoogleAPIKey, let googleMapsAPIKey else { return }
        GMSServices.provideAPIKey(googleMapsAPIKey)
        _ = PlacesClient.provideAPIKey(googleMapsAPIKey)
    }
    
    static func load() -> AppConfiguration {
        let key = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_API_KEY") as? String
        return AppConfiguration(googleMapsAPIKey: key)
    }
}

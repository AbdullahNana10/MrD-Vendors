//
//  MrDVendorsApp.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

@main
struct MrDVendorsApp: App {
    
    @StateObject private var vendorListViewModel: VendorListViewModel
    @StateObject private var placeSearchViewModel: PlaceSearchViewModel
    @StateObject private var settingsViewModel: SettingsViewModel
    @AppStorage(AppearancePreference.storageKey) private var appearance: AppearancePreference = .system
    private let hasGoogleAPIKey: Bool
    
    init() {
        let configuration = AppConfiguration.load()
        MainActor.assumeIsolated {
            configuration.configureGoogleServices()
        }
        hasGoogleAPIKey = configuration.hasGoogleAPIKey
        
        let keychainService = KeychainService()
        let networkService = NetworkService(tokenProvider: { keychainService.retrieveToken() })
        let repository = VendorRepository(networkService: networkService,
                                          endpoint: configuration.vendorsEndpoint,
                                          persistence: VendorPersistence())
        
        _vendorListViewModel = StateObject(
            wrappedValue: VendorListViewModel(repository: repository,
                                              tokenProvider: { keychainService.retrieveToken() })
        )
        _placeSearchViewModel = StateObject(
            wrappedValue: PlaceSearchViewModel(
                placesService: GooglePlacesService(isConfigured: configuration.hasGoogleAPIKey)
            )
        )
        _settingsViewModel = StateObject(
            wrappedValue: SettingsViewModel(keychainService: keychainService)
        )
    }
    
    var body: some Scene {
        WindowGroup {
            RootView(vendorListViewModel: vendorListViewModel,
                     placeSearchViewModel: placeSearchViewModel,
                     settingsViewModel: settingsViewModel,
                     hasGoogleAPIKey: hasGoogleAPIKey)
            .preferredColorScheme(appearance.colorScheme)
        }
    }
}

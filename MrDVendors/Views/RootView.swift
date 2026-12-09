//
//  RootView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct RootView: View {
    
    @ObservedObject var vendorListViewModel: VendorListViewModel
    @ObservedObject var placeSearchViewModel: PlaceSearchViewModel
    @ObservedObject var settingsViewModel: SettingsViewModel
    let hasGoogleAPIKey: Bool
    
    @State private var selectedTab: Tab = .vendors
    
    private enum Tab {
        
        case vendors, map, settings
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            VendorListView(viewModel: vendorListViewModel,
                           placeSearchViewModel: placeSearchViewModel,
                           onShowMap: { vendor in
                               vendorListViewModel.select(vendor)
                               selectedTab = .map
                           })
            .tabItem { Label("vendors_title", systemImage: "list.bullet") }
            .tag(Tab.vendors)
            
            MapView(viewModel: vendorListViewModel, hasGoogleAPIKey: hasGoogleAPIKey)
                .tabItem { Label("map_title", systemImage: "map") }
                .tag(Tab.map)
            
            SettingsView(viewModel: settingsViewModel)
                .tabItem { Label("settings_title", systemImage: "gearshape") }
                .tag(Tab.settings)
        }
    }
}

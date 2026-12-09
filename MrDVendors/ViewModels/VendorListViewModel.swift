//
//  VendorListViewModel.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

struct CameraTarget: Equatable {
    
    let latitude: Double
    let longitude: Double
    let zoom: Float = 15
    let id = UUID()
}

@MainActor
final class VendorListViewModel: ObservableObject {
    
    @Published private(set) var vendors: [Vendor] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText = ""
    @Published private(set) var selectedVendorID: String?
    @Published private(set) var cameraTarget: CameraTarget?
    
    private let repository: VendorRepositoryProtocol
    private let tokenProvider: () -> String?
    private var hasLoaded = false
    private var lastLoadedToken: String?
    
    init(repository: VendorRepositoryProtocol,
         tokenProvider: @escaping () -> String? = { nil }) {
        self.repository = repository
        self.tokenProvider = tokenProvider
    }
    
    var filteredVendors: [Vendor] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return vendors }
        return vendors.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.address.localizedCaseInsensitiveContains(query)
        }
    }
    
    var selectedVendor: Vendor? {
        vendors.first { $0.id == selectedVendorID }
    }
    
    var isEmpty: Bool {
        filteredVendors.isEmpty
    }
    
    func loadIfNeeded() async {
        guard !hasLoaded || tokenProvider() != lastLoadedToken else { return }
        await load()
    }
    
    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let token = tokenProvider()
        do {
            vendors = try await repository.fetchVendors()
            hasLoaded = true
            lastLoadedToken = token
            if let selectedVendorID, !vendors.contains(where: { $0.id == selectedVendorID }) {
                self.selectedVendorID = nil
            }
        } catch let error as APIError {
            lastLoadedToken = token
            if error == .unauthorized {
                hasLoaded = false
                vendors = []
                selectedVendorID = nil
                cameraTarget = nil
            }
            errorMessage = error.errorDescription
        } catch {
            lastLoadedToken = token
            errorMessage = APIError.networkUnavailable.errorDescription
        }
    }
    
    func refresh() async {
        hasLoaded = false
        await load()
    }
    
    func toggleFavorite(for vendorID: String) {
        guard let index = vendors.firstIndex(where: { $0.id == vendorID }) else { return }
        vendors[index].isFavorite.toggle()
        repository.saveVendors(vendors)
    }
    
    func select(_ vendor: Vendor) {
        selectedVendorID = vendor.id
        if vendor.hasValidCoordinates, let coordinate = vendor.coordinate {
            cameraTarget = CameraTarget(latitude: coordinate.lat,
                                        longitude: coordinate.lng)
        }
    }
    
    func selectVendor(id: String?) {
        selectedVendorID = id
    }
    
    @discardableResult
    func addVendor(from place: Place) -> Vendor {
        if let existing = vendors.first(where: { $0.id == place.id }) {
            select(existing)
            return existing
        }
        let vendor = place.makeVendor()
        vendors.append(vendor)
        repository.saveVendors(vendors)
        select(vendor)
        return vendor
    }
}

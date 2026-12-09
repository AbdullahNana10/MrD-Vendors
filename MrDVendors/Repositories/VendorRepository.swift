//
//  VendorRepository.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

protocol VendorRepositoryProtocol {
    func fetchVendors() async throws -> [Vendor]
    func saveVendors(_ vendors: [Vendor])
}

final class VendorRepository: VendorRepositoryProtocol {
    
    private let networkService: NetworkService
    private let endpoint: URL
    private let persistence: VendorPersistence
    
    init(networkService: NetworkService,
         endpoint: URL,
         persistence: VendorPersistence) {
        self.networkService = networkService
        self.endpoint = endpoint
        self.persistence = persistence
    }
    
    func fetchVendors() async throws -> [Vendor] {
        let saved = persistence.load() ?? []
        do {
            var vendors = try await networkService.loadVendors(from: endpoint)
            for savedVendor in saved {
                if let index = vendors.firstIndex(where: { $0.id == savedVendor.id }) {
                    vendors[index].isFavorite = savedVendor.isFavorite
                } else {
                    vendors.append(savedVendor)
                }
            }
            return vendors
        } catch let error as APIError where error == .unauthorized {
            throw error
        } catch {
            if !saved.isEmpty { return saved }
            throw error
        }
    }
    
    func saveVendors(_ vendors: [Vendor]) {
        persistence.save(vendors)
    }
}

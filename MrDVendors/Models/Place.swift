//
//  Place.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

struct Place: Identifiable, Equatable {
    
    let id: String
    let name: String
    let address: String
    let latitude: Double?
    let longitude: Double?
    
    var hasValidCoordinates: Bool {
        guard let latitude, let longitude else { return false }
        return (-90...90).contains(latitude) && (-180...180).contains(longitude)
    }
    
    func makeVendor() -> Vendor {
        var coordinate: Vendor.Coordinate?
        if hasValidCoordinates, let latitude, let longitude {
            coordinate = Vendor.Coordinate(lat: latitude, lng: longitude)
        }
        return Vendor(id: id, name: name, address: address, coordinate: coordinate)
    }
}

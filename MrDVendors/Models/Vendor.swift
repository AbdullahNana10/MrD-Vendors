//
//  Vendor.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import CoreLocation
import Foundation

struct Vendor: Identifiable, Codable, Equatable {
    
    let id: String
    var name: String
    var address: String
    var coordinate: Coordinate?
    var isFavorite: Bool
    var updatedAt: Date?
    
    struct Coordinate: Codable, Equatable {
        
        let lat: Double
        let lng: Double
        
        var location: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: lat, longitude: lng)
        }
    }
    
    init(id: String,
         name: String,
         address: String,
         coordinate: Coordinate? = nil,
         isFavorite: Bool = false,
         updatedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.address = address
        self.coordinate = coordinate
        self.isFavorite = isFavorite
        self.updatedAt = updatedAt
    }
    
    var hasValidCoordinates: Bool {
        guard let coordinate else { return false }
        return (-90...90).contains(coordinate.lat) && (-180...180).contains(coordinate.lng)
    }
}

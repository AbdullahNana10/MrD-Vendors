//
//  GoogleMapView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI
import UIKit
import GoogleMaps

struct GoogleMapView: UIViewRepresentable {
    
    @Environment(\.colorScheme) private var colorScheme
    
    let vendors: [Vendor]
    let selectedVendorID: String?
    let cameraTarget: CameraTarget?
    let onMarkerSelected: (String) -> Void
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onMarkerSelected: onMarkerSelected)
    }
    
    func makeUIView(context: Context) -> GMSMapView {
        let firstVendor = vendors.first(where: \.hasValidCoordinates)
        let camera = GMSCameraPosition.camera(withLatitude: firstVendor?.coordinate?.lat ?? -26.1083,
                                              longitude: firstVendor?.coordinate?.lng ?? 28.0542,
                                              zoom: 12)
        let mapView = GMSMapView()
        mapView.overrideUserInterfaceStyle = colorScheme.userInterfaceStyle
        mapView.camera = camera
        mapView.delegate = context.coordinator
        mapView.settings.compassButton = true
        return mapView
    }
    
    func updateUIView(_ mapView: GMSMapView, context: Context) {
        context.coordinator.onMarkerSelected = onMarkerSelected
        context.coordinator.update(mapView: mapView,
                                   vendors: vendors,
                                   selectedVendorID: selectedVendorID,
                                   cameraTarget: cameraTarget,
                                   userInterfaceStyle: colorScheme.userInterfaceStyle)
    }
    
    final class Coordinator: NSObject, GMSMapViewDelegate {
        
        var onMarkerSelected: (String) -> Void
        private var markers: [String: GMSMarker] = [:]
        private var shownVendors: [Vendor] = []
        private var shownCameraTargetID: UUID?
        
        init(onMarkerSelected: @escaping (String) -> Void) {
            self.onMarkerSelected = onMarkerSelected
        }
        
        func update(mapView: GMSMapView,
                    vendors: [Vendor],
                    selectedVendorID: String?,
                    cameraTarget: CameraTarget?,
                    userInterfaceStyle: UIUserInterfaceStyle) {
            mapView.overrideUserInterfaceStyle = userInterfaceStyle
            
            if vendors != shownVendors {
                shownVendors = vendors
                rebuildMarkers(on: mapView)
            }
            
            let selectedImage = userInterfaceStyle == .dark ? Self.darkSelectedImage : Self.lightSelectedImage
            for (id, marker) in markers {
                let isSelected = id == selectedVendorID
                marker.icon = isSelected ? selectedImage : nil
                marker.zIndex = isSelected ? 1 : 0
            }
            
            if let cameraTarget, cameraTarget.id != shownCameraTargetID {
                shownCameraTargetID = cameraTarget.id
                let position = GMSCameraPosition.camera(withLatitude: cameraTarget.latitude,
                                                        longitude: cameraTarget.longitude,
                                                        zoom: cameraTarget.zoom)
                mapView.animate(to: position)
            }
        }
        
        private func rebuildMarkers(on mapView: GMSMapView) {
            markers.values.forEach { $0.map = nil }
            markers.removeAll()
            for vendor in shownVendors where vendor.hasValidCoordinates {
                guard let coordinate = vendor.coordinate else { continue }
                let marker = GMSMarker(position: coordinate.location)
                marker.title = vendor.name
                marker.snippet = vendor.address
                marker.userData = vendor.id
                marker.map = mapView
                markers[vendor.id] = marker
            }
        }
        
        private static let lightSelectedImage = GMSMarker.markerImage(
            with: UIColor.systemTeal.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)))
        private static let darkSelectedImage = GMSMarker.markerImage(
            with: UIColor.systemTeal.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
        
        func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
            if let vendorID = marker.userData as? String {
                onMarkerSelected(vendorID)
            }
            return false
        }
    }
}

extension ColorScheme {
    
    var userInterfaceStyle: UIUserInterfaceStyle {
        self == .dark ? .dark : .light
    }
}

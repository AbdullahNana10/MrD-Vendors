//
//  MapView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct MapView: View {
    
    @ObservedObject var viewModel: VendorListViewModel
    let hasGoogleAPIKey: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if hasGoogleAPIKey {
                GoogleMapView(vendors: viewModel.vendors,
                              selectedVendorID: viewModel.selectedVendorID,
                              cameraTarget: viewModel.cameraTarget,
                              onMarkerSelected: { viewModel.selectVendor(id: $0) })
                    .ignoresSafeArea()
            } else {
                EmptyStateView(title: "map_unavailable_title",
                               message: "map_unavailable_message",
                               systemImage: "map.slash")
            }
            
            if let vendor = viewModel.selectedVendor {
                SelectedVendorCard(vendor: vendor,
                                   onFavorite: { viewModel.toggleFavorite(for: vendor.id) },
                                   onDismiss: { viewModel.selectVendor(id: nil) })
                    .padding(16)
            }
        }
    }
}

private struct SelectedVendorCard: View {
    
    let vendor: Vendor
    var onFavorite: () -> Void
    var onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vendor.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(vendor.address)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            FavoriteButton(isFavorite: vendor.isFavorite) {
                onFavorite()
            }
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
            }
            .accessibilityLabel("common_dismiss")
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.14), radius: 12, y: 4)
    }
}

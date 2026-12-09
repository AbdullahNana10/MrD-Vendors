//
//  VendorRowView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct VendorRowView: View {
    
    let vendor: Vendor
    var isSelected = false
    var onFavorite: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            avatar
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
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(vendor.name), \(vendor.address)")
    }
    
    private var avatar: some View {
        ZStack {
            Circle()
                .fill(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
            Text(initials)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color.white : Color.secondary)
        }
        .frame(width: 44, height: 44)
    }
    
    private var initials: String {
        vendor.name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()
    }
}

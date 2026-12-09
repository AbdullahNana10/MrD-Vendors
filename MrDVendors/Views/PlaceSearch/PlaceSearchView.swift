//
//  PlaceSearchView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct PlaceSearchView: View {
    
    @ObservedObject var viewModel: PlaceSearchViewModel
    var onPlaceSelected: (Place) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("places_add_title")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $viewModel.query, prompt: "places_search_prompt")
                .autocorrectionDisabled()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("places_cancel") { dismiss() }
                    }
                }
        }
        .task(id: viewModel.query) {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            await viewModel.search()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if viewModel.isSearching {
            LoadingView(message: "places_loading")
        } else if let error = viewModel.errorMessage {
            ErrorView(message: error) {
                Task { await viewModel.search() }
            }
        } else if viewModel.results.isEmpty {
            if viewModel.query.isEmpty {
                EmptyStateView(title: "places_prompt_title",
                               message: "places_prompt_message",
                               systemImage: "mappin.and.ellipse")
            } else {
                EmptyStateView(title: "places_empty_title",
                               message: "places_empty_message",
                               systemImage: "magnifyingglass")
            }
        } else {
            List(viewModel.results) { place in
                Button {
                    onPlaceSelected(place)
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "mappin.and.ellipse")
                        VStack(alignment: .leading, spacing: 4) {
                            Text(place.name)
                                .font(.headline)
                            Text(place.address.isEmpty ? "—" : place.address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.insetGrouped)
        }
    }
}

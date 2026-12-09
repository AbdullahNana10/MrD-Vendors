//
//  VendorListView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct VendorListView: View {
    
    @ObservedObject var viewModel: VendorListViewModel
    @ObservedObject var placeSearchViewModel: PlaceSearchViewModel
    var onShowMap: (Vendor) -> Void
    
    @State private var isShowingPlaceSearch = false
    @State private var pendingPlace: Place?
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("vendors_title")
                .searchable(text: $viewModel.searchText, prompt: "vendors_search_prompt")
                .autocorrectionDisabled()
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button { isShowingPlaceSearch = true } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("vendors_add_accessibility")
                    }
                }
                .sheet(isPresented: $isShowingPlaceSearch, onDismiss: handleSheetDismissed) {
                    PlaceSearchView(viewModel: placeSearchViewModel,
                                    onPlaceSelected: { place in
                                        pendingPlace = place
                                        isShowingPlaceSearch = false
                                    })
                }
        }
        .task { await viewModel.loadIfNeeded() }
        .onAppear { Task { await viewModel.loadIfNeeded() } }
    }
    
    private func handleSheetDismissed() {
        guard let pendingPlace else { return }
        self.pendingPlace = nil
        let vendor = viewModel.addVendor(from: pendingPlace)
        if vendor.hasValidCoordinates {
            onShowMap(vendor)
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.vendors.isEmpty {
            LoadingView()
        } else if let error = viewModel.errorMessage, viewModel.vendors.isEmpty {
            ErrorView(message: error) {
                Task { await viewModel.load() }
            }
        } else if viewModel.isEmpty {
            if viewModel.searchText.isEmpty {
                EmptyStateView(title: "vendors_empty_title",
                               message: "vendors_empty_message",
                               systemImage: "mappin.and.ellipse",
                               actionTitle: "vendors_add_action",
                               onAction: { isShowingPlaceSearch = true })
            } else {
                EmptyStateView(title: "vendors_no_results_title",
                               message: "vendors_no_results_message",
                               systemImage: "magnifyingglass")
            }
        } else {
            vendorList
        }
    }
    
    private var vendorList: some View {
        List {
            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }
            Section {
                ForEach(viewModel.filteredVendors) { vendor in
                    Button {
                        onShowMap(vendor)
                    } label: {
                        VendorRowView(vendor: vendor,
                                      isSelected: viewModel.selectedVendorID == vendor.id,
                                      onFavorite: { viewModel.toggleFavorite(for: vendor.id) })
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable { await viewModel.refresh() }
    }
}

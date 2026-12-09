//
//  VendorTests.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation
import XCTest
@testable import MrDVendors

final class VendorTests: XCTestCase {
    
    func testDecodingVendors() throws {
        let json = """
        [
            {
                "id": "ven-001",
                "name": "Mr D Pizza — Cape Town CBD",
                "address": "12 Loop St, Cape Town, 8000",
                "coordinate": { "lat": -33.918861, "lng": 18.4233 },
                "isFavorite": false,
                "updatedAt": "2025-06-01T12:00:00Z"
            },
            {
                "id": "ven-002",
                "name": "Online Only",
                "address": "Cape Town",
                "isFavorite": false
            }
        ]
        """
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let vendors = try decoder.decode([Vendor].self, from: Data(json.utf8))
        
        XCTAssertEqual(vendors.count, 2)
        XCTAssertEqual(vendors[0].name, "Mr D Pizza — Cape Town CBD")
        XCTAssertEqual(vendors[0].address, "12 Loop St, Cape Town, 8000")
        XCTAssertEqual(vendors[0].coordinate?.lat, -33.918861)
        XCTAssertEqual(vendors[0].coordinate?.lng, 18.4233)
        XCTAssertFalse(vendors[0].isFavorite)
        XCTAssertEqual(vendors[0].updatedAt, ISO8601DateFormatter().date(from: "2025-06-01T12:00:00Z"))
        XCTAssertTrue(vendors[0].hasValidCoordinates)
        XCTAssertNil(vendors[1].coordinate)
        XCTAssertNil(vendors[1].updatedAt)
        XCTAssertFalse(vendors[1].hasValidCoordinates)
    }
}

@MainActor
final class VendorListViewModelTests: XCTestCase {
    
    private var repository: StubVendorRepository!
    private var sut: VendorListViewModel!
    
    override func setUp() {
        super.setUp()
        repository = StubVendorRepository(vendors: [
            Vendor(id: "ven-001", name: "Mr D Pizza — Cape Town CBD", address: "12 Loop St, Cape Town, 8000",
                   coordinate: Vendor.Coordinate(lat: -33.918861, lng: 18.4233)),
            Vendor(id: "ven-002", name: "Sea Point Express", address: "48 Regent Road, Sea Point, Cape Town, 8060",
                   coordinate: Vendor.Coordinate(lat: -33.9175, lng: 18.377), isFavorite: true),
        ])
        let stubRepository = repository!
        sut = VendorListViewModel(repository: stubRepository,
                                  tokenProvider: { stubRepository.token })
    }
    
    func testLoadPopulatesVendors() async {
        await sut.load()
        
        XCTAssertEqual(sut.vendors.count, 2)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }
    
    func testLoadFailureShowsError() async {
        repository.error = APIError.networkUnavailable
        
        await sut.load()
        
        XCTAssertTrue(sut.vendors.isEmpty)
        XCTAssertNotNil(sut.errorMessage)
    }
    
    func testToggleFavoriteSavesVendors() async {
        await sut.load()
        
        sut.toggleFavorite(for: "ven-001")
        
        XCTAssertTrue(sut.vendors[0].isFavorite)
        XCTAssertEqual(repository.savedVendors?.first?.isFavorite, true)
    }
    
    func testSearchFiltersVendors() async {
        await sut.load()
        
        sut.searchText = "sea point"
        
        XCTAssertEqual(sut.filteredVendors.map(\.id), ["ven-002"])
    }
    
    func testSelectMovesCameraToVendor() async {
        await sut.load()
        
        sut.select(sut.vendors[0])
        
        XCTAssertEqual(sut.selectedVendorID, "ven-001")
        XCTAssertEqual(sut.cameraTarget?.latitude, -33.918861)
        XCTAssertEqual(sut.cameraTarget?.longitude, 18.4233)
    }
    
    func testSelectVendorByIDDoesNotMoveCamera() async {
        await sut.load()
        
        sut.selectVendor(id: "ven-002")
        
        XCTAssertEqual(sut.selectedVendor?.name, "Sea Point Express")
        XCTAssertNil(sut.cameraTarget)
    }
    
    func testLoadIfNeededReloadsWhenTokenChanges() async {
        repository.token = "mrD_token_example_123"
        await sut.loadIfNeeded()
        XCTAssertEqual(sut.vendors.count, 2)
        XCTAssertEqual(repository.fetchCallCount, 1)
        
        await sut.loadIfNeeded()
        XCTAssertEqual(repository.fetchCallCount, 1)
        
        repository.token = nil
        repository.error = APIError.unauthorized
        await sut.loadIfNeeded()
        XCTAssertEqual(repository.fetchCallCount, 2)
        XCTAssertTrue(sut.vendors.isEmpty)
        XCTAssertNotNil(sut.errorMessage)
        
        repository.token = "mrD_token_example_123"
        repository.error = nil
        await sut.loadIfNeeded()
        XCTAssertEqual(sut.vendors.count, 2)
        XCTAssertNil(sut.errorMessage)
    }
    
    func testAddVendorFromPlaceSelectsIt() async {
        await sut.load()
        let place = Place(id: "p1", name: "Truth Coffee", address: "36 Buiten Street, Cape Town",
                          latitude: -33.9254, longitude: 18.4189)
        
        let vendor = sut.addVendor(from: place)
        
        XCTAssertEqual(vendor.name, "Truth Coffee")
        XCTAssertEqual(vendor.coordinate?.lat, -33.9254)
        XCTAssertEqual(vendor.coordinate?.lng, 18.4189)
        XCTAssertEqual(sut.vendors.count, 3)
        XCTAssertEqual(sut.selectedVendorID, "p1")
    }
}

final class NetworkServiceTests: XCTestCase {
    
    func testLoadVendorsWithDemoTokenSucceeds() async throws {
        let service = NetworkService(tokenProvider: { "mrD_token_example_123" })
        
        let vendors = try await service.loadVendors(from: try demoEndpoint())
        
        XCTAssertEqual(vendors.map(\.id), ["ven-001"])
    }
    
    func testLoadVendorsWithoutTokenIsUnauthorized() async throws {
        let service = NetworkService(tokenProvider: { nil })
        
        do {
            _ = try await service.loadVendors(from: try demoEndpoint())
            XCTFail("Expected unauthorized without a token")
        } catch let error as APIError {
            XCTAssertEqual(error, .unauthorized)
        }
    }
    
    func testLoadVendorsWithWrongTokenIsUnauthorized() async throws {
        let service = NetworkService(tokenProvider: { "not-the-token" })
        
        do {
            _ = try await service.loadVendors(from: try demoEndpoint())
            XCTFail("Expected unauthorized with a wrong token")
        } catch let error as APIError {
            XCTAssertEqual(error, .unauthorized)
        }
    }
    
    private func demoEndpoint() throws -> URL {
        let json = """
        {
            "requiresToken": true,
            "validToken": "mrD_token_example_123",
            "vendors": [
                {
                    "id": "ven-001",
                    "name": "Mr D Pizza — Cape Town CBD",
                    "address": "12 Loop St, Cape Town, 8000",
                    "coordinate": { "lat": -33.918861, "lng": 18.4233 },
                    "isFavorite": false,
                    "updatedAt": "2025-06-01T12:00:00Z"
                }
            ]
        }
        """
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("demo-vendors-\(UUID().uuidString).json")
        try Data(json.utf8).write(to: url)
        return url
    }
}

private final class StubVendorRepository: VendorRepositoryProtocol {
    
    var vendors: [Vendor]
    var error: Error?
    var token: String?
    private(set) var savedVendors: [Vendor]?
    private(set) var fetchCallCount = 0
    
    init(vendors: [Vendor]) {
        self.vendors = vendors
    }
    
    func fetchVendors() async throws -> [Vendor] {
        fetchCallCount += 1
        if let error { throw error }
        return vendors
    }
    
    func saveVendors(_ vendors: [Vendor]) {
        savedVendors = vendors
    }
}

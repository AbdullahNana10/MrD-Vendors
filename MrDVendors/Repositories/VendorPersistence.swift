//
//  VendorPersistence.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

struct VendorPersistence {
    
    let fileURL: URL
    
    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let directory = FileManager.default.urls(for: .applicationSupportDirectory,
                                                     in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory())
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            self.fileURL = directory.appendingPathComponent("vendors-cache.json")
        }
    }
    
    func load() -> [Vendor]? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode([Vendor].self, from: data)
    }
    
    func save(_ vendors: [Vendor]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(vendors) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}

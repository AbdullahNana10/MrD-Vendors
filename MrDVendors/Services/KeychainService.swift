//
//  KeychainService.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation
import Security

enum KeychainError: Error {
    
    case unexpectedStatus(OSStatus)
    case invalidData
}

protocol KeychainServiceProtocol {
    
    func saveToken(_ token: String) throws
    func retrieveToken() -> String?
    func deleteToken() throws
    var hasToken: Bool { get }
}

final class KeychainService: KeychainServiceProtocol {
    
    private let service: String
    private let account = "session_token"
    
    init(service: String = Bundle.main.bundleIdentifier ?? "com.mrdvendors.app") {
        self.service = service
    }
    
    var hasToken: Bool { retrieveToken() != nil }
    
    func saveToken(_ token: String) throws {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let data = trimmed.data(using: .utf8) else {
            throw KeychainError.invalidData
        }
        SecItemDelete(baseQuery as CFDictionary)
        
        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
    
    func retrieveToken() -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let token = String(data: data, encoding: .utf8),
              !token.isEmpty
                else { return nil }
        return token
    }
    
    func deleteToken() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
    
    private var baseQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }
}

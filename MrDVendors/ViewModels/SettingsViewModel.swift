//
//  SettingsViewModel.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    
    @Published var tokenInput = ""
    @Published private(set) var isTokenConfigured = false
    @Published private(set) var statusMessage: String?
    @Published private(set) var errorMessage: String?
    
    private let keychainService: KeychainServiceProtocol
    
    init(keychainService: KeychainServiceProtocol) {
        self.keychainService = keychainService
    }
    
    var canSave: Bool {
        !tokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func refreshStatus() {
        isTokenConfigured = keychainService.hasToken
    }
    
    func saveToken() {
        let token = tokenInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else {
            errorMessage = NSLocalizedString("settings_empty_token_error", comment: "")
            statusMessage = nil
            return
        }
        do {
            try keychainService.saveToken(token)
            tokenInput = ""
            isTokenConfigured = true
            errorMessage = nil
            statusMessage = NSLocalizedString("settings_token_saved", comment: "")
        } catch {
            errorMessage = NSLocalizedString("settings_token_save_failed", comment: "")
            statusMessage = nil
        }
    }
    
    func clearToken() {
        do {
            try keychainService.deleteToken()
            tokenInput = ""
            isTokenConfigured = false
            errorMessage = nil
            statusMessage = NSLocalizedString("settings_token_removed", comment: "")
        } catch {
            errorMessage = NSLocalizedString("settings_token_remove_failed", comment: "")
            statusMessage = nil
        }
    }
}

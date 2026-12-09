//
//  AppearancePreference.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

enum AppearancePreference: String, CaseIterable, Identifiable {
    
    case system
    case light
    case dark
    
    static let storageKey = "appearance_preference"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .system: NSLocalizedString("appearance_system", comment: "")
        case .light: NSLocalizedString("appearance_light", comment: "")
        case .dark: NSLocalizedString("appearance_dark", comment: "")
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

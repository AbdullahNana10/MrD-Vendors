//
//  SettingsView.swift
//  MrD Vendors
//
//  Created by Abdullah Nana on 2026/12/05.
//

import SwiftUI

struct SettingsView: View {
    
    @ObservedObject private var viewModel: SettingsViewModel
    @AppStorage(AppearancePreference.storageKey) private var appearance: AppearancePreference = .system
    
    @State private var isTokenVisible = false
    
    init(viewModel: SettingsViewModel) {
        _viewModel = ObservedObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            List {
                appearanceSection
                tokenSection
                statusSection
                if let message = viewModel.statusMessage {
                    Section {
                        Label(message, systemImage: "checkmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(.green)
                    }
                }
                if let error = viewModel.errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("settings_title")
            .onAppear { viewModel.refreshStatus() }
            .onDisappear { isTokenVisible = false }
        }
    }
    
    private var appearanceSection: some View {
        Section {
            Picker("appearance_section", selection: $appearance) {
                ForEach(AppearancePreference.allCases) { preference in
                    Text(preference.title).tag(preference)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("appearance_section")
        } footer: {
            Text("appearance_footer")
        }
    }
    
    private var tokenSection: some View {
        Section {
            HStack(spacing: 8) {
                tokenField
                Button {
                    isTokenVisible.toggle()
                } label: {
                    Image(systemName: isTokenVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isTokenVisible ? "settings_token_hide" : "settings_token_show")
            }
            Button("settings_save_token") { viewModel.saveToken() }
                .disabled(!viewModel.canSave)
            if viewModel.isTokenConfigured {
                Button("settings_clear_token", role: .destructive) { viewModel.clearToken() }
            }
        } header: {
            Text("settings_token_section")
        } footer: {
            Text("settings_token_footer")
        }
    }
    
    private var statusSection: some View {
        Section("settings_status_section") {
            HStack {
                Image(systemName: viewModel.isTokenConfigured ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(viewModel.isTokenConfigured ? Color.green : Color.secondary)
                Text(viewModel.isTokenConfigured ? "settings_token_configured" : "settings_no_token_configured")
            }
        }
    }
    
    @ViewBuilder
    private var tokenField: some View {
        if isTokenVisible {
            TextField("settings_token_placeholder", text: $viewModel.tokenInput)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        } else {
            SecureField("settings_token_placeholder", text: $viewModel.tokenInput)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }
}

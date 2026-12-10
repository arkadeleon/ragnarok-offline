//
//  ConfigurationProfileView.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/10.
//

import SwiftUI

struct ConfigurationProfileView: View {
    var profileID: ServerConfigurationProfile.ID
    var mode: ServerConfigurationMode
    @Binding var preferences: ServerConfigurationPreferences
    var isEditable: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var profileName = ""
    @State private var isSelectingProfile = false
    @State private var isShowingResetConfirmation = false
    @State private var isShowingDeleteConfirmation = false

    var body: some View {
        profileForm
            .confirmationDialog(
                String(localized: "view.profile.reset.confirm_title", bundle: .module),
                isPresented: $isShowingResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(String(localized: "view.profile.reset", bundle: .module), role: .destructive) {
                    preferences.resetProfile(profileID)
                }
            } message: {
                Text(String(localized: "view.profile.reset.confirm_message", bundle: .module))
            }
            .confirmationDialog(
                String(localized: "view.profile.delete.confirm_title", bundle: .module),
                isPresented: $isShowingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button(String(localized: "view.profile.delete", bundle: .module), role: .destructive) {
                    dismiss()
                    Task { @MainActor in
                        preferences.deleteProfile(profileID)
                    }
                }
            } message: {
                Text(String(localized: "view.profile.delete.confirm_message", bundle: .module))
            }
    }

    @ViewBuilder
    private var profileForm: some View {
        if let profile = preferences.profile(for: profileID) {
            Form {
                if !profile.isPreset {
                    Section {
                        TextField(
                            String(localized: "view.profile.name_placeholder", bundle: .module),
                            text: $profileName
                        )
                        .disabled(!isEditable)
                        .onChange(of: profileName) { _, newValue in
                            preferences.renameProfile(profileID, to: newValue)
                        }
                    } header: {
                        Text(String(localized: "view.profile.name", bundle: .module))
                    }
                }

                Section {
                    ForEach(availableCategories) { category in
                        let modifiedCount = preferences.modifiedFieldCount(
                            in: category,
                            in: profileID,
                            mode: mode
                        )
                        NavigationLink {
                            ConfigurationCategoryView(
                                profileID: profileID,
                                category: category,
                                mode: mode,
                                preferences: $preferences,
                                isEditable: isEditable
                            )
                        } label: {
                            HStack {
                                Label(category.title, systemImage: category.systemImage)

                                Spacer()

                                if modifiedCount > 0 {
                                    let format = String(localized: "view.category.modified_count", bundle: .module)
                                    Text(String(format: format, locale: .current, Int64(modifiedCount)))
                                        .font(.caption)
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "view.section.categories", bundle: .module))
                }

                let showsUseButton = !preferences.isSelected(profileID, for: mode) || isSelectingProfile
                if showsUseButton || isEditable {
                    Section {
                        if showsUseButton {
                            Button {
                                isSelectingProfile = true
                                preferences.selectProfile(profileID, for: mode)
                                dismiss()
                            } label: {
                                Text(String(localized: "view.profile.use", bundle: .module))
                            }
                            .disabled(!isEditable)
                        }

                        if isEditable {
                            Button {
                                let format = String(localized: "view.profile.duplicate_name", bundle: .module)
                                let duplicatedName = String(format: format, locale: .current, profile.name)
                                preferences.addCustomProfile(name: duplicatedName, duplicating: profileID)
                                dismiss()
                            } label: {
                                Text(String(localized: "view.profile.duplicate", bundle: .module))
                            }

                            if !profile.isPreset && preferences.hasCustomizations(in: profileID, mode: mode) {
                                Button(role: .destructive) {
                                    isShowingResetConfirmation = true
                                } label: {
                                    Text(String(localized: "view.profile.reset", bundle: .module))
                                }
                            }

                            if !profile.isPreset {
                                Button(role: .destructive) {
                                    isShowingDeleteConfirmation = true
                                } label: {
                                    Text(String(localized: "view.profile.delete", bundle: .module))
                                }
                            }
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .safeAreaInset(edge: .bottom) {
                if preferences.hasCustomizations(for: mode) {
                    ConfigurationRestartNotice()
                }
            }
            .navigationTitle(profile.name)
            .onAppear {
                profileName = profile.name
            }
        }
    }

    private var availableCategories: [ConfigurationCategory] {
        ConfigurationField.availableCategories(for: mode)
    }
}

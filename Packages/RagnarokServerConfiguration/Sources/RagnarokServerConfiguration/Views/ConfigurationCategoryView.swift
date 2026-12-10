//
//  ConfigurationCategoryView.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/9.
//

import SwiftUI

struct ConfigurationCategoryView: View {
    var profileID: ServerConfigurationProfile.ID
    var category: ConfigurationCategory
    var mode: ServerConfigurationMode
    @Binding var preferences: ServerConfigurationPreferences
    var isEditable: Bool

    @State private var isShowingResetConfirmation = false

    var body: some View {
        Form {
            Section {
                ForEach(fields) { field in
                    ConfigurationFieldRow(
                        field: field,
                        value: preferences.value(for: field, in: profileID),
                        isModified: preferences.isModified(field, in: profileID),
                        isDependencySatisfied: preferences.areDependenciesSatisfied(for: field, in: profileID),
                        isEditable: canEdit,
                        onChange: { newValue in
                            preferences.setValue(newValue, for: field.id, in: profileID, mode: mode)
                        },
                        onReset: {
                            preferences.resetField(field.id, in: profileID)
                        }
                    )
                }
            }

            if canEdit && preferences.hasCustomizations(in: category, in: profileID, mode: mode) {
                Section {
                    Button(role: .destructive) {
                        isShowingResetConfirmation = true
                    } label: {
                        Text(String(localized: "view.reset_category", bundle: .module))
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
        .navigationTitle(category.title)
        .confirmationDialog(
            String(localized: "view.reset_category.confirm_title", bundle: .module),
            isPresented: $isShowingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(String(localized: "view.reset_category", bundle: .module), role: .destructive) {
                preferences.resetCategory(category, in: profileID, mode: mode)
            }
        }
    }

    private var fields: [ConfigurationField] {
        ConfigurationField.fields(in: category, for: mode)
    }

    private var canEdit: Bool {
        isEditable && !(preferences.profile(for: profileID)?.isPreset ?? true)
    }
}

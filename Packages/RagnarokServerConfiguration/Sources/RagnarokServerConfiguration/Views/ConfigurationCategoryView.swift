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
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom) {
            if preferences.hasCustomizations(for: mode) {
                ConfigurationRestartNotice()
            }
        }
        .navigationTitle(category.title)
    }

    private var fields: [ConfigurationField] {
        ConfigurationField.fields(in: category, for: mode)
    }

    private var canEdit: Bool {
        isEditable && !(preferences.profile(for: profileID)?.isPreset ?? true)
    }
}

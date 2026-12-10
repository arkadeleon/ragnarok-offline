//
//  ConfigurationCategoryView.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/9.
//

import SwiftUI

struct ConfigurationCategoryView: View {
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
                        value: preferences.value(for: field, mode: mode),
                        isModified: preferences.isModified(field, mode: mode),
                        isDependencySatisfied: preferences.areDependenciesSatisfied(for: field, mode: mode),
                        isEditable: isEditable,
                        onChange: { newValue in
                            preferences.setValue(newValue, for: field.id, mode: mode)
                        },
                        onReset: {
                            preferences.resetField(field.id, mode: mode)
                        }
                    )
                }
            }

            if preferences.hasCustomizations(in: category, mode: mode) {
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
                preferences.resetCategory(category, mode: mode)
            }
        }
    }

    private var fields: [ConfigurationField] {
        ConfigurationField.fields(in: category, for: mode)
    }
}

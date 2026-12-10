//
//  ServerConfigurationView.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/9.
//

import SwiftUI

public struct ServerConfigurationView: View {
    public var mode: ServerConfigurationMode
    @Binding public var preferences: ServerConfigurationPreferences
    public var isEditable: Bool

    @State private var isShowingResetAllConfirmation = false

    public var body: some View {
        Form {
            Section {
                ForEach(ConfigurationPreset.all) { preset in
                    let isSelected = preferences.matchesPreset(preset, mode: mode)
                    Button {
                        preferences.applyPreset(preset, mode: mode)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.title)
                                    .foregroundStyle(.primary)
                                Text(preset.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!isEditable)
                }
            } header: {
                Text(String(localized: "view.section.presets", bundle: .module))
            }

            Section {
                ForEach(availableCategories) { category in
                    let modifiedCount = preferences.modifiedFieldCount(in: category, mode: mode)
                    NavigationLink {
                        ConfigurationCategoryView(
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

            if preferences.hasCustomizations(for: mode) {
                Section {
                    Button(role: .destructive) {
                        isShowingResetAllConfirmation = true
                    } label: {
                        Text(String(localized: "view.reset_all", bundle: .module))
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
        .navigationTitle(String(localized: "view.title", bundle: .module))
        .confirmationDialog(
            String(localized: "view.reset_all.confirm_title", bundle: .module),
            isPresented: $isShowingResetAllConfirmation,
            titleVisibility: .visible
        ) {
            Button(String(localized: "view.reset_all", bundle: .module), role: .destructive) {
                preferences.reset(for: mode)
            }
        } message: {
            Text(String(localized: "view.reset_all.confirm_message", bundle: .module))
        }
    }

    private var availableCategories: [ConfigurationCategory] {
        ConfigurationField.availableCategories(for: mode)
    }

    public init(
        mode: ServerConfigurationMode,
        preferences: Binding<ServerConfigurationPreferences>,
        isEditable: Bool = true
    ) {
        self.mode = mode
        self._preferences = preferences
        self.isEditable = isEditable
    }
}

#Preview {
    @Previewable @State var preferences = ServerConfigurationPreferences()

    NavigationStack {
        ServerConfigurationView(
            mode: .renewal,
            preferences: $preferences,
            isEditable: true
        )
    }
}

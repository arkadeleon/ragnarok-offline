//
//  ServerConfigurationPreferences.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

public struct ServerConfigurationPreferences: Codable, Equatable, Sendable {
    static let currentSchemaVersion = 1

    public let schemaVersion: Int
    var customValuesByMode: [ServerConfigurationMode : [ConfigurationField.ID : ConfigurationValue]]

    public init() {
        self.schemaVersion = Self.currentSchemaVersion
        self.customValuesByMode = [:]
    }

    public func configuration(for mode: ServerConfigurationMode) -> ServerConfigurationOutput {
        let builder = ConfigurationBuilder()
        return builder.build(mode: mode, customValues: customValues(for: mode))
    }

    public func hasCustomizations(for mode: ServerConfigurationMode) -> Bool {
        let builder = ConfigurationBuilder()
        let modeValues = customValues(for: mode)
        return ConfigurationField.all.contains { field in
            field.modeScope.applies(to: mode) && builder.isModified(field.id, customValues: modeValues)
        }
    }

    public mutating func reset(for mode: ServerConfigurationMode) {
        customValuesByMode[mode] = nil
    }

    public mutating func resetAll() {
        customValuesByMode.removeAll()
    }

    // MARK: - Internal Editing Helpers

    func customValues(for mode: ServerConfigurationMode) -> [ConfigurationField.ID : ConfigurationValue] {
        customValuesByMode[mode] ?? [:]
    }

    mutating func setValue(
        _ value: ConfigurationValue,
        for fieldID: ConfigurationField.ID,
        mode: ServerConfigurationMode
    ) {
        guard !ConfigurationField.protectedIDs.contains(fieldID),
              let field = ConfigurationField.field(for: fieldID),
              field.modeScope.applies(to: mode),
              field.validate(value) == nil else {
            return
        }

        var modeValues = customValues(for: mode)
        if value == field.effectiveDefault {
            modeValues.removeValue(forKey: fieldID)
        } else {
            modeValues[fieldID] = value
        }
        customValuesByMode[mode] = modeValues.isEmpty ? nil : modeValues
    }

    mutating func resetField(
        _ fieldID: ConfigurationField.ID,
        mode: ServerConfigurationMode
    ) {
        var modeValues = customValues(for: mode)
        modeValues.removeValue(forKey: fieldID)
        customValuesByMode[mode] = modeValues.isEmpty ? nil : modeValues
    }

    mutating func resetCategory(
        _ category: ConfigurationCategory,
        mode: ServerConfigurationMode
    ) {
        var modeValues = customValues(for: mode)
        for field in ConfigurationField.fields(in: category, for: mode) {
            modeValues.removeValue(forKey: field.id)
        }
        customValuesByMode[mode] = modeValues.isEmpty ? nil : modeValues
    }

    mutating func applyPreset(
        _ preset: ConfigurationPreset,
        mode: ServerConfigurationMode
    ) {
        reset(for: mode)
        for (fieldID, value) in preset.values {
            setValue(value, for: fieldID, mode: mode)
        }
    }
}

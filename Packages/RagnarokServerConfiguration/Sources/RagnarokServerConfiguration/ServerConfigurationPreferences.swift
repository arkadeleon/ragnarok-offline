//
//  ServerConfigurationPreferences.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

public struct ServerConfigurationPreferences: Codable, Equatable, Sendable {
    static let currentSchemaVersion = 1

    public let schemaVersion: Int
    var customProfiles: [ServerConfigurationProfile]
    var selectedProfileIDByMode: [ServerConfigurationMode : ServerConfigurationProfile.ID]

    public init() {
        self.schemaVersion = Self.currentSchemaVersion
        self.customProfiles = []
        self.selectedProfileIDByMode = [:]
    }

    // MARK: - Public API

    public func configuration(for mode: ServerConfigurationMode) -> ServerConfigurationOutput {
        let builder = ConfigurationBuilder()
        return builder.build(mode: mode, customValues: selectedProfile(for: mode).values)
    }

    public func hasCustomizations(for mode: ServerConfigurationMode) -> Bool {
        hasCustomizations(in: selectedProfileID(for: mode), mode: mode)
    }

    public mutating func reset(for mode: ServerConfigurationMode) {
        selectedProfileIDByMode[mode] = nil
    }

    public mutating func resetAll() {
        selectedProfileIDByMode.removeAll()
        customProfiles.removeAll()
    }

    // MARK: - Querying

    var presetProfiles: [ServerConfigurationProfile] {
        ServerConfigurationProfile.presets
    }

    func profile(for id: ServerConfigurationProfile.ID) -> ServerConfigurationProfile? {
        if let preset = ServerConfigurationProfile.presets.first(where: { $0.id == id }) {
            return preset
        }
        return customProfiles.first(where: { $0.id == id })
    }

    func selectedProfileID(for mode: ServerConfigurationMode) -> ServerConfigurationProfile.ID {
        if let id = selectedProfileIDByMode[mode], profile(for: id) != nil {
            return id
        }
        return ServerConfigurationProfile.officialID
    }

    func selectedProfile(for mode: ServerConfigurationMode) -> ServerConfigurationProfile {
        profile(for: selectedProfileID(for: mode)) ?? .official
    }

    func isSelected(
        _ profileID: ServerConfigurationProfile.ID,
        for mode: ServerConfigurationMode
    ) -> Bool {
        selectedProfileID(for: mode) == profileID
    }

    func values(for profileID: ServerConfigurationProfile.ID) -> [ConfigurationField.ID : ConfigurationValue] {
        profile(for: profileID)?.values ?? [:]
    }

    func value(
        for field: ConfigurationField,
        in profileID: ServerConfigurationProfile.ID
    ) -> ConfigurationValue {
        let builder = ConfigurationBuilder()
        return builder.effectiveValue(for: field.id, customValues: values(for: profileID))
            ?? field.effectiveDefault
    }

    func isModified(
        _ field: ConfigurationField,
        in profileID: ServerConfigurationProfile.ID
    ) -> Bool {
        let builder = ConfigurationBuilder()
        return builder.isModified(field.id, customValues: values(for: profileID))
    }

    func areDependenciesSatisfied(
        for field: ConfigurationField,
        in profileID: ServerConfigurationProfile.ID
    ) -> Bool {
        let builder = ConfigurationBuilder()
        return builder.areDependenciesSatisfied(for: field, customValues: values(for: profileID))
    }

    func hasCustomizations(
        in profileID: ServerConfigurationProfile.ID,
        mode: ServerConfigurationMode
    ) -> Bool {
        let builder = ConfigurationBuilder()
        let profileValues = values(for: profileID)
        return ConfigurationField.all.contains { field in
            field.modeScope.applies(to: mode) && builder.isModified(field.id, customValues: profileValues)
        }
    }

    func hasCustomizations(
        in category: ConfigurationCategory,
        in profileID: ServerConfigurationProfile.ID,
        mode: ServerConfigurationMode
    ) -> Bool {
        modifiedFieldCount(in: category, in: profileID, mode: mode) > 0
    }

    func modifiedFieldCount(
        in category: ConfigurationCategory,
        in profileID: ServerConfigurationProfile.ID,
        mode: ServerConfigurationMode
    ) -> Int {
        let builder = ConfigurationBuilder()
        let profileValues = values(for: profileID)
        return ConfigurationField.fields(in: category, for: mode).count { field in
            builder.isModified(field.id, customValues: profileValues)
        }
    }

    // MARK: - Editing

    mutating func selectProfile(
        _ profileID: ServerConfigurationProfile.ID,
        for mode: ServerConfigurationMode
    ) {
        guard profile(for: profileID) != nil else {
            return
        }
        if profileID == ServerConfigurationProfile.officialID {
            selectedProfileIDByMode[mode] = nil
        } else {
            selectedProfileIDByMode[mode] = profileID
        }
    }

    @discardableResult
    mutating func addCustomProfile(
        name: String? = nil,
        duplicating sourceProfileID: ServerConfigurationProfile.ID? = nil
    ) -> ServerConfigurationProfile {
        let trimmedName = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let resolvedName = trimmedName.isEmpty ? nextDefaultProfileName() : trimmedName
        let duplicatedValues = sourceProfileID.map { values(for: $0) } ?? [:]
        let profile = ServerConfigurationProfile.custom(name: resolvedName, values: duplicatedValues)
        customProfiles.append(profile)
        return profile
    }

    private func nextDefaultProfileName() -> String {
        let baseName = String(localized: "view.profile.default_name", bundle: .module)
        let existingNames = Set(customProfiles.map(\.name))
        if !existingNames.contains(baseName) {
            return baseName
        }

        var index = 2
        while existingNames.contains("\(baseName) \(index)") {
            index += 1
        }
        return "\(baseName) \(index)"
    }

    mutating func renameProfile(
        _ profileID: ServerConfigurationProfile.ID,
        to name: String
    ) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              let index = customProfiles.firstIndex(where: { $0.id == profileID }) else {
            return
        }
        customProfiles[index].name = trimmedName
    }

    mutating func deleteProfile(_ profileID: ServerConfigurationProfile.ID) {
        customProfiles.removeAll { $0.id == profileID }
        for mode in ServerConfigurationMode.allCases where selectedProfileIDByMode[mode] == profileID {
            selectedProfileIDByMode[mode] = nil
        }
    }

    mutating func setValue(
        _ value: ConfigurationValue,
        for fieldID: ConfigurationField.ID,
        in profileID: ServerConfigurationProfile.ID,
        mode: ServerConfigurationMode
    ) {
        guard let index = customProfiles.firstIndex(where: { $0.id == profileID }),
              !ConfigurationField.protectedIDs.contains(fieldID),
              let field = ConfigurationField.field(for: fieldID),
              field.modeScope.applies(to: mode),
              field.validate(value) == nil else {
            return
        }

        if value == field.effectiveDefault {
            customProfiles[index].values.removeValue(forKey: fieldID)
        } else {
            customProfiles[index].values[fieldID] = value
        }
    }

    mutating func resetField(
        _ fieldID: ConfigurationField.ID,
        in profileID: ServerConfigurationProfile.ID
    ) {
        guard let index = customProfiles.firstIndex(where: { $0.id == profileID }) else {
            return
        }
        customProfiles[index].values.removeValue(forKey: fieldID)
    }

    mutating func resetCategory(
        _ category: ConfigurationCategory,
        in profileID: ServerConfigurationProfile.ID,
        mode: ServerConfigurationMode
    ) {
        guard let index = customProfiles.firstIndex(where: { $0.id == profileID }) else {
            return
        }
        for field in ConfigurationField.fields(in: category, for: mode) {
            customProfiles[index].values.removeValue(forKey: field.id)
        }
    }

    mutating func resetProfile(_ profileID: ServerConfigurationProfile.ID) {
        guard let index = customProfiles.firstIndex(where: { $0.id == profileID }) else {
            return
        }
        customProfiles[index].values.removeAll()
    }
}

//
//  ConfigurationBuilder.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

struct ConfigurationBuilder: Sendable {
    /// Required baseline configuration for local servers.
    static let appBaseline = ServerConfigurationOutput(
        battleConf: """
            area_size: 26
            max_walk_path: 32
            """,
        charConf: """
            login_ip: 127.0.0.1
            stdout_with_ansisequence: yes
            char_name_option: 0
            char_del_delay: 0
            pincode_enabled: no
            """,
        groups: """
            Header:
              Type: PLAYER_GROUP_DB
              Version: 1

            Body:
              - Id: 0
                Commands:
                  mapmove: true
            """,
        loginConf: """
            stdout_with_ansisequence: yes
            new_account: yes
            """,
        mapConf: """
            char_ip: 127.0.0.1
            stdout_with_ansisequence: yes
            """,
        webConf: """
            stdout_with_ansisequence: yes
            """
    )

    let baseline: ServerConfigurationOutput
    let fieldsByID: [ConfigurationField.ID : ConfigurationField]
    let protectedFieldIDs: Set<ConfigurationField.ID>

    init(
        baseline: ServerConfigurationOutput = Self.appBaseline,
        fieldsByID: [ConfigurationField.ID : ConfigurationField] = ConfigurationField.byID,
        protectedFieldIDs: Set<ConfigurationField.ID> = ConfigurationField.protectedIDs
    ) {
        self.baseline = baseline
        self.fieldsByID = fieldsByID
        self.protectedFieldIDs = protectedFieldIDs
    }

    func effectiveValue(
        for fieldID: ConfigurationField.ID,
        customValues: [ConfigurationField.ID : ConfigurationValue]
    ) -> ConfigurationValue? {
        guard let field = fieldsByID[fieldID] else {
            return nil
        }
        guard !protectedFieldIDs.contains(fieldID),
              let customValue = customValues[fieldID],
              field.validate(customValue) == nil else {
            return field.effectiveDefault
        }
        return customValue
    }

    func isModified(
        _ fieldID: ConfigurationField.ID,
        customValues: [ConfigurationField.ID : ConfigurationValue]
    ) -> Bool {
        guard let field = fieldsByID[fieldID],
              let value = effectiveValue(for: fieldID, customValues: customValues) else {
            return false
        }
        return value != field.effectiveDefault
    }

    func areDependenciesSatisfied(
        for field: ConfigurationField,
        customValues: [ConfigurationField.ID : ConfigurationValue]
    ) -> Bool {
        field.dependencies.allSatisfy { dependency in
            dependency.isSatisfied { id in
                effectiveValue(for: id, customValues: customValues)
            }
        }
    }

    func build(
        mode: ServerConfigurationMode,
        customValues: [ConfigurationField.ID : ConfigurationValue]
    ) -> ServerConfigurationOutput {
        var linesByTarget: [ConfigurationTarget : [String]] = [:]

        for fieldID in customValues.keys.sorted() {
            guard !protectedFieldIDs.contains(fieldID),
                  let field = fieldsByID[fieldID],
                  field.modeScope.applies(to: mode),
                  field.target != .groupsCommands,
                  field.target != .groupsPermissions,
                  let value = customValues[fieldID],
                  field.validate(value) == nil else {
                continue
            }

            for entry in field.serializedEntries(for: value) {
                guard !protectedFieldIDs.contains(ConfigurationField.ID(target: field.target, key: entry.key)) else {
                    continue
                }
                linesByTarget[field.target, default: []].append("\(entry.key): \(entry.value)")
            }
        }

        var configuration = baseline
        configuration.battleConf = buildConf(baseline: configuration.battleConf, appending: linesByTarget[.battleConf])
        configuration.charConf = buildConf(baseline: configuration.charConf, appending: linesByTarget[.charConf])
        configuration.groups = buildGroups(mode: mode, customValues: customValues)
        configuration.loginConf = buildConf(baseline: configuration.loginConf, appending: linesByTarget[.loginConf])
        configuration.mapConf = buildConf(baseline: configuration.mapConf, appending: linesByTarget[.mapConf])
        configuration.webConf = buildConf(baseline: configuration.webConf, appending: linesByTarget[.webConf])
        configuration.interConf = buildConf(baseline: configuration.interConf, appending: linesByTarget[.interConf])
        return configuration
    }

    private func buildConf(baseline: String?, appending lines: [String]?) -> String? {
        guard let lines, !lines.isEmpty else {
            return baseline
        }
        let joined = lines.joined(separator: "\n")
        if let baseline, !baseline.isEmpty {
            return baseline + "\n" + joined
        }
        return joined
    }

    private func buildGroups(
        mode: ServerConfigurationMode,
        customValues: [ConfigurationField.ID : ConfigurationValue]
    ) -> String? {
        var commandOverrides: [(key: String, value: Bool)] = []
        var permissionOverrides: [(key: String, value: Bool)] = []

        for field in fieldsByID.values.sorted(by: { $0.key < $1.key }) {
            guard field.modeScope.applies(to: mode),
                  let value = effectiveValue(for: field.id, customValues: customValues)?.boolValue,
                  .bool(value) != field.confDefault else {
                continue
            }
            switch field.target {
            case .groupsCommands:
                commandOverrides.append((key: field.key, value: value))
            case .groupsPermissions:
                permissionOverrides.append((key: field.key, value: value))
            default:
                break
            }
        }

        guard !commandOverrides.isEmpty || !permissionOverrides.isEmpty else {
            return nil
        }

        var lines = [
            "Header:",
            "  Type: PLAYER_GROUP_DB",
            "  Version: 1",
            "",
            "Body:",
            "  - Id: 0",
        ]

        if !commandOverrides.isEmpty {
            lines.append("    Commands:")
            for entry in commandOverrides {
                lines.append("      \(entry.key): \(entry.value ? "true" : "false")")
            }
        }

        if !permissionOverrides.isEmpty {
            lines.append("    Permissions:")
            for entry in permissionOverrides {
                lines.append("      \(entry.key): \(entry.value ? "true" : "false")")
            }
        }

        return lines.joined(separator: "\n")
    }
}

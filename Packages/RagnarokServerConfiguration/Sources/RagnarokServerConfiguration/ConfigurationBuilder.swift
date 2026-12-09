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
                  jobchange: true
                  alive: true
                  heal: true
                  item: true
                  baselevelup: true
                  joblevelup: true
                  monster: true
                  zeny: true
                  str: true
                  agi: true
                  vit: true
                  int: true
                  dex: true
                  luk: true
                  mount_peco: true
                  autoloot: true
                  effect: true
                  allskill: true
                Permissions:
                  any_warp: true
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
        fields: [ConfigurationField] = ConfigurationField.all,
        protectedFieldIDs: Set<ConfigurationField.ID> = ConfigurationField.protectedIDs
    ) {
        self.baseline = baseline
        self.fieldsByID = Dictionary(uniqueKeysWithValues: fields.map { ($0.id, $0) })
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
        var linesByFile: [ConfigurationTargetFile : [String]] = [:]

        for fieldID in customValues.keys.sorted() {
            guard !protectedFieldIDs.contains(fieldID),
                  let field = fieldsByID[fieldID],
                  field.modeScope.applies(to: mode),
                  let value = customValues[fieldID],
                  value != field.effectiveDefault,
                  field.validate(value) == nil else {
                continue
            }

            let line = "\(field.key): \(field.serialize(value))"
            linesByFile[field.targetFile, default: []].append(line)
        }

        var configuration = baseline
        configuration.battleConf = appendLines(linesByFile[.battleConf], to: configuration.battleConf)
        configuration.charConf = appendLines(linesByFile[.charConf], to: configuration.charConf)
        configuration.loginConf = appendLines(linesByFile[.loginConf], to: configuration.loginConf)
        configuration.mapConf = appendLines(linesByFile[.mapConf], to: configuration.mapConf)
        configuration.webConf = appendLines(linesByFile[.webConf], to: configuration.webConf)
        configuration.interConf = appendLines(linesByFile[.interConf], to: configuration.interConf)
        return configuration
    }

    private func appendLines(_ lines: [String]?, to existing: String?) -> String? {
        guard let lines, !lines.isEmpty else {
            return existing
        }
        let joined = lines.joined(separator: "\n")
        if let existing, !existing.isEmpty {
            return existing + "\n" + joined
        }
        return joined
    }
}

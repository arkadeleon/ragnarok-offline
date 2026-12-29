//
//  ServerConfigurationProfile.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/10.
//

import Foundation

struct ServerConfigurationProfile: Identifiable, Codable, Hashable, Sendable {
    static let officialID = "official"
    static let lowRateID = "low_rate"
    static let midRateID = "mid_rate"
    static let highRateID = "high_rate"
    static let developmentID = "development"

    static let official = ServerConfigurationProfile(
        id: officialID,
        name: String(localized: "preset.official.title", bundle: .module),
        description: String(localized: "preset.official.description", bundle: .module),
        isPreset: true,
        values: [:]
    )

    static let lowRate = ServerConfigurationProfile(
        id: lowRateID,
        name: String(localized: "preset.low_rate.title", bundle: .module),
        description: String(localized: "preset.low_rate.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(target: .battleConf, key: "base_exp_rate"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "job_exp_rate"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "quest_exp_rate"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "mvp_exp_rate"): .int(500),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_common"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_heal"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_use"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_equip"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_card"): .int(500),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_mvp"): .int(500),
        ]
    )

    static let midRate = ServerConfigurationProfile(
        id: midRateID,
        name: String(localized: "preset.mid_rate.title", bundle: .module),
        description: String(localized: "preset.mid_rate.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(target: .battleConf, key: "base_exp_rate"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "job_exp_rate"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "quest_exp_rate"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "mvp_exp_rate"): .int(5000),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_common"): .int(1000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_heal"): .int(1000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_use"): .int(1000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_equip"): .int(1000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_card"): .int(2000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_mvp"): .int(1000),
        ]
    )

    static let highRate = ServerConfigurationProfile(
        id: highRateID,
        name: String(localized: "preset.high_rate.title", bundle: .module),
        description: String(localized: "preset.high_rate.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(target: .battleConf, key: "base_exp_rate"): .int(50000),
            ConfigurationField.ID(target: .battleConf, key: "job_exp_rate"): .int(50000),
            ConfigurationField.ID(target: .battleConf, key: "quest_exp_rate"): .int(50000),
            ConfigurationField.ID(target: .battleConf, key: "mvp_exp_rate"): .int(50000),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_common"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_heal"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_use"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_equip"): .int(5000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_card"): .int(10000),
            ConfigurationField.ID(target: .battleConf, key: "item_rate_mvp"): .int(5000),
        ]
    )

    static let development = ServerConfigurationProfile(
        id: developmentID,
        name: String(localized: "preset.development.title", bundle: .module),
        description: String(localized: "preset.development.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(target: .groupsCommands, key: "jobchange"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "alive"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "heal"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "item"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "baselevelup"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "joblevelup"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "monster"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "zeny"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "str"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "agi"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "vit"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "int"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "dex"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "luk"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "mount_peco"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "autoloot"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "effect"): .bool(true),
            ConfigurationField.ID(target: .groupsCommands, key: "allskill"): .bool(true),
            ConfigurationField.ID(target: .groupsPermissions, key: "any_warp"): .bool(true),
        ]
    )

    static let presets: [ServerConfigurationProfile] = [
        .official,
        .lowRate,
        .midRate,
        .highRate,
        .development,
    ]

    let id: String
    var name: String
    var description: String?
    let isPreset: Bool
    var values: [ConfigurationField.ID : ConfigurationValue]

    static func custom(
        id: String = UUID().uuidString,
        name: String,
        values: [ConfigurationField.ID : ConfigurationValue] = [:]
    ) -> ServerConfigurationProfile {
        ServerConfigurationProfile(
            id: id,
            name: name,
            description: nil,
            isPreset: false,
            values: values
        )
    }
}

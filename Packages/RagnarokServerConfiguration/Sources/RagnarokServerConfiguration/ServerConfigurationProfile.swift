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
            ConfigurationField.ID(targetFile: .battleConf, key: "base_exp_rate"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "job_exp_rate"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "quest_exp_rate"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "mvp_exp_rate"): .int(500),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_common"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_heal"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_use"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_equip"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_card"): .int(500),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_mvp"): .int(500),
        ]
    )

    static let midRate = ServerConfigurationProfile(
        id: midRateID,
        name: String(localized: "preset.mid_rate.title", bundle: .module),
        description: String(localized: "preset.mid_rate.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(targetFile: .battleConf, key: "base_exp_rate"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "job_exp_rate"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "quest_exp_rate"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "mvp_exp_rate"): .int(5000),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_common"): .int(1000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_heal"): .int(1000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_use"): .int(1000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_equip"): .int(1000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_card"): .int(2000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_mvp"): .int(1000),
        ]
    )

    static let highRate = ServerConfigurationProfile(
        id: highRateID,
        name: String(localized: "preset.high_rate.title", bundle: .module),
        description: String(localized: "preset.high_rate.description", bundle: .module),
        isPreset: true,
        values: [
            ConfigurationField.ID(targetFile: .battleConf, key: "base_exp_rate"): .int(50000),
            ConfigurationField.ID(targetFile: .battleConf, key: "job_exp_rate"): .int(50000),
            ConfigurationField.ID(targetFile: .battleConf, key: "quest_exp_rate"): .int(50000),
            ConfigurationField.ID(targetFile: .battleConf, key: "mvp_exp_rate"): .int(50000),
            ConfigurationField.deathPenaltyTypeID: .int(0),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_common"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_heal"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_use"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_equip"): .int(5000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_card"): .int(10000),
            ConfigurationField.ID(targetFile: .battleConf, key: "item_rate_mvp"): .int(5000),
        ]
    )

    static let presets: [ServerConfigurationProfile] = [
        .official,
        .lowRate,
        .midRate,
        .highRate,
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

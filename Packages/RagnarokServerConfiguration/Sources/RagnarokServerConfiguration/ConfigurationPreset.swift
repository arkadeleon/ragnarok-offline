//
//  ConfigurationPreset.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

struct ConfigurationPreset: Identifiable, Hashable, Sendable {
    let id: String
    let titleKey: String
    let descriptionKey: String
    let values: [ConfigurationField.ID : ConfigurationValue]

    static let official = ConfigurationPreset(
        id: "official",
        titleKey: "preset.official.title",
        descriptionKey: "preset.official.description",
        values: [:]
    )

    static let lowRate = ConfigurationPreset(
        id: "low_rate",
        titleKey: "preset.low_rate.title",
        descriptionKey: "preset.low_rate.description",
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

    static let highRate = ConfigurationPreset(
        id: "high_rate",
        titleKey: "preset.high_rate.title",
        descriptionKey: "preset.high_rate.description",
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

    static let all: [ConfigurationPreset] = [
        .official,
        .lowRate,
        .highRate,
    ]
}

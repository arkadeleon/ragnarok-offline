//
//  HomunculusCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationCategory {
    static let homunculus: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let homunculusLevelRange = 0...275

        return ConfigurationCategory(
            id: "homunculus",
            title: String(localized: "category.homunculus.title", bundle: .module),
            systemImage: "flask",
            sections: [
                Section(
                    id: "homunculus.care_evolution",
                    title: String(localized: "section.homunculus.care_evolution.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_friendly_rate",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [100, 200, 500, 1000]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.homunculus_friendly_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_friendly_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "hom_rename",
                            sourceFile: "battle/homunc.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.hom_rename.title", bundle: .module),
                            description: String(localized: "field.battle_conf.hom_rename.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_evo_intimacy_need",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [10_000, 45_000, 91_100]),
                            confDefault: .int(91_100),
                            title: String(localized: "field.battle_conf.homunculus_evo_intimacy_need.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_evo_intimacy_need.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_evo_intimacy_reset",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [1000, 10_000, 50_000]),
                            confDefault: .int(1000),
                            title: String(localized: "field.battle_conf.homunculus_evo_intimacy_reset.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_evo_intimacy_reset.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_autofeed_always",
                            sourceFile: "battle/homunc.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.homunculus_autofeed_always.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_autofeed_always.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "homunculus.growth_levels",
                    title: String(localized: "section.homunculus.growth_levels.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_show_growth",
                            sourceFile: "battle/homunc.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.homunculus_show_growth.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_show_growth.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_max_level",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: homunculusLevelRange, unit: .none, quickValues: [99, 150, 200, 275]),
                            confDefault: .int(99),
                            title: String(localized: "field.battle_conf.homunculus_max_level.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_max_level.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_S_max_level",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: homunculusLevelRange, unit: .none, quickValues: [150, 200, 250, 275]),
                            confDefault: .int(275),
                            title: String(localized: "field.battle_conf.homunculus_S_max_level.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_S_max_level.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_exp_gain",
                            sourceFile: "battle/homunc.conf",
                            modeScope: .renewalOnly,
                            kind: .int(range: 0...100, unit: .percentage(base: 1), quickValues: [10, 25, 50, 100]),
                            confDefault: .int(10),
                            title: String(localized: "field.battle_conf.homunculus_exp_gain.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_exp_gain.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "homunculus.behavior",
                    title: String(localized: "section.homunculus.behavior.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_autoloot",
                            sourceFile: "battle/homunc.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.homunculus_autoloot.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_autoloot.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "homunculus_auto_vapor",
                            sourceFile: "battle/homunc.conf",
                            kind: .int(range: 0...100, unit: .percentage(base: 1), quickValues: [0, 50, 80, 100]),
                            confDefault: .int(80),
                            title: String(localized: "field.battle_conf.homunculus_auto_vapor.title", bundle: .module),
                            description: String(localized: "field.battle_conf.homunculus_auto_vapor.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "hom_setting",
                            sourceFile: "battle/homunc.conf",
                            kind: .bitmask(
                                options: [
                                    .init(bit: 0x01, title: String(localized: "field.battle_conf.hom_setting.bit.1", bundle: .module)),
                                    .init(bit: 0x04, title: String(localized: "field.battle_conf.hom_setting.bit.4", bundle: .module)),
                                    .init(bit: 0x08, title: String(localized: "field.battle_conf.hom_setting.bit.8", bundle: .module)),
                                    .init(bit: 0x10, title: String(localized: "field.battle_conf.hom_setting.bit.16", bundle: .module)),
                                    .init(bit: 0x20, title: String(localized: "field.battle_conf.hom_setting.bit.32", bundle: .module)),
                                ],
                                hexEncoded: true
                            ),
                            confDefault: .int(0x3D),
                            title: String(localized: "field.battle_conf.hom_setting.title", bundle: .module),
                            description: String(localized: "field.battle_conf.hom_setting.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}

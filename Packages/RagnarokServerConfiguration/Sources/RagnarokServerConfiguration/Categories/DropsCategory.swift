//
//  DropsCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

extension ConfigurationCategory {
    static let drops: ConfigurationCategory = {
        let dropRange = 0...1_000_000
        let dropQuickValues = [100, 200, 500, 1000, 5000]
        let nonNegativeInt32Range = 0...Int(Int32.max)

        return ConfigurationCategory(
            id: "drops",
            title: String(localized: "category.drops.title", bundle: .module),
            systemImage: "shippingbox",
            sections: [
                Section(
                    id: "drops.rates",
                    title: String(localized: "section.drops.rates.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_common",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_common.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_common.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_heal",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_heal.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_heal.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_use",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_use.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_use.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_equip",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_equip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_equip.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_card",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_card.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_card.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_mvp",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_mvp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_mvp.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "drops.boss_mvp_rates",
                    title: String(localized: "section.drops.boss_mvp_rates.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_common_boss",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_common_boss.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_common_boss.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_common_mvp",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_common_mvp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_common_mvp.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_equip_boss",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_equip_boss.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_equip_boss.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_equip_mvp",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_equip_mvp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_equip_mvp.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_card_boss",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_card_boss.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_card_boss.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_card_mvp",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_card_mvp.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_card_mvp.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "drops.special_rates",
                    title: String(localized: "section.drops.special_rates.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_adddrop",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_adddrop.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_adddrop.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_group_rate",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_group_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_group_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_rate_treasure",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: dropRange, unit: .multiplier(base: 100), quickValues: dropQuickValues),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_rate_treasure.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_rate_treasure.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "drops.limits",
                    title: String(localized: "section.drops.limits.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_drop_common",
                            sourceFile: "battle/drops.conf",
                            kind: .intRange(
                                minKey: "item_drop_common_min",
                                maxKey: "item_drop_common_max",
                                minRange: 0...10_000,
                                maxRange: 1...10_000,
                                unit: .percentage(base: 100)
                            ),
                            confDefault: .intRange(1...10_000),
                            title: String(localized: "field.battle_conf.item_drop_common.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_drop_common.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_drop_equip",
                            sourceFile: "battle/drops.conf",
                            kind: .intRange(
                                minKey: "item_drop_equip_min",
                                maxKey: "item_drop_equip_max",
                                minRange: 0...10_000,
                                maxRange: 1...10_000,
                                unit: .percentage(base: 100)
                            ),
                            confDefault: .intRange(1...10_000),
                            title: String(localized: "field.battle_conf.item_drop_equip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_drop_equip.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_drop_card",
                            sourceFile: "battle/drops.conf",
                            kind: .intRange(
                                minKey: "item_drop_card_min",
                                maxKey: "item_drop_card_max",
                                minRange: 0...10_000,
                                maxRange: 1...10_000,
                                unit: .percentage(base: 100)
                            ),
                            confDefault: .intRange(1...10_000),
                            title: String(localized: "field.battle_conf.item_drop_card.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_drop_card.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "drop_rate_cap",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [5000, 9000, 10_000]),
                            confDefault: .int(9000),
                            title: String(localized: "field.battle_conf.drop_rate_cap.title", bundle: .module),
                            description: String(localized: "field.battle_conf.drop_rate_cap.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "drops.mechanics",
                    title: String(localized: "section.drops.mechanics.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_auto_get",
                            sourceFile: "battle/drops.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.item_auto_get.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_auto_get.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "flooritem_lifetime",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: 1000...Int(Int32.max), unit: .milliseconds, quickValues: [30_000, 60_000, 120_000, 300_000]),
                            confDefault: .int(60_000),
                            title: String(localized: "field.battle_conf.flooritem_lifetime.title", bundle: .module),
                            description: String(localized: "field.battle_conf.flooritem_lifetime.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_drop_mvp_mode",
                            sourceFile: "battle/drops.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.item_drop_mvp_mode.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.item_drop_mvp_mode.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.item_drop_mvp_mode.option.2", bundle: .module)),
                            ]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.item_drop_mvp_mode.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_drop_mvp_mode.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_logarithmic_drops",
                            sourceFile: "battle/drops.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.item_logarithmic_drops.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_logarithmic_drops.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "drops_by_luk",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [0, 10, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.drops_by_luk.title", bundle: .module),
                            description: String(localized: "field.battle_conf.drops_by_luk.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "drops_by_luk2",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [0, 10, 50, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.drops_by_luk2.title", bundle: .module),
                            description: String(localized: "field.battle_conf.drops_by_luk2.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "rare_drop_announce",
                            sourceFile: "battle/drops.conf",
                            kind: .int(range: 0...10_000, unit: .percentage(base: 100), quickValues: [0, 1, 10, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.rare_drop_announce.title", bundle: .module),
                            description: String(localized: "field.battle_conf.rare_drop_announce.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "rndopt_drop_pillar",
                            sourceFile: "battle/drops.conf",
                            kind: .bool(format: .onOff),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.rndopt_drop_pillar.title", bundle: .module),
                            description: String(localized: "field.battle_conf.rndopt_drop_pillar.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "enable_bonus_map_drops",
                            sourceFile: "battle/drops.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.enable_bonus_map_drops.title", bundle: .module),
                            description: String(localized: "field.battle_conf.enable_bonus_map_drops.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}

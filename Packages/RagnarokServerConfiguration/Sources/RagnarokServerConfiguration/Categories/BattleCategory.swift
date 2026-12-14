//
//  BattleCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationField {
    static let agiPenaltyTypeID = ID(target: .battleConf, key: "agi_penalty_type")
    static let vitPenaltyTypeID = ID(target: .battleConf, key: "vit_penalty_type")
}

extension ConfigurationCategory {
    static let battle: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let positiveInt32Range = 1...Int(Int32.max)
        let mobCountRange = 2...Int(Int32.max)
        let agiPenaltyEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.agiPenaltyTypeID,
            predicate: .notEquals(.int(0))
        )
        let vitPenaltyEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.vitPenaltyTypeID,
            predicate: .notEquals(.int(0))
        )

        return ConfigurationCategory(
            id: "battle",
            title: String(localized: "category.battle.title", bundle: .module),
            systemImage: "burst",
            sections: [
                Section(
                    id: "battle.ammo",
                    title: String(localized: "section.battle.ammo.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "arrow_decrement",
                            sourceFile: "battle/battle.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.arrow_decrement.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.arrow_decrement.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.arrow_decrement.option.2", bundle: .module)),
                            ]),
                            confDefault: .int(1),
                            title: String(localized: "field.battle_conf.arrow_decrement.title", bundle: .module),
                            description: String(localized: "field.battle_conf.arrow_decrement.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "ammo_unequip",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.ammo_unequip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.ammo_unequip.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "ammo_check_weapon",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.ammo_check_weapon.title", bundle: .module),
                            description: String(localized: "field.battle_conf.ammo_check_weapon.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "battle.hit_critical",
                    title: String(localized: "section.battle.hit_critical.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "hitrate",
                            sourceFile: "battle/battle.conf",
                            kind: .intRange(
                                minKey: "min_hitrate",
                                maxKey: "max_hitrate",
                                minRange: 0...100,
                                maxRange: 0...100,
                                unit: .percentage(base: 1)
                            ),
                            confDefault: .intRange(5...100),
                            title: String(localized: "field.battle_conf.hitrate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.hitrate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "critical_rate",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.critical_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.critical_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "mob_critical_rate",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [0, 50, 100, 150]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.mob_critical_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.mob_critical_rate.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "battle.mobbing_penalty",
                    title: String(localized: "section.battle.mobbing_penalty.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "agi_penalty_type",
                            sourceFile: "battle/battle.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.agi_penalty_type.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.agi_penalty_type.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.agi_penalty_type.option.2", bundle: .module)),
                            ]),
                            confDefault: .int(1),
                            title: String(localized: "field.battle_conf.agi_penalty_type.title", bundle: .module),
                            description: String(localized: "field.battle_conf.agi_penalty_type.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "agi_penalty_count",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: mobCountRange, unit: .none, quickValues: [2, 3, 5, 10]),
                            confDefault: .int(3),
                            dependencies: [agiPenaltyEnabled],
                            title: String(localized: "field.battle_conf.agi_penalty_count.title", bundle: .module),
                            description: String(localized: "field.battle_conf.agi_penalty_count.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "agi_penalty_num",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .none, quickValues: [0, 5, 10, 20]),
                            confDefault: .int(10),
                            dependencies: [agiPenaltyEnabled],
                            title: String(localized: "field.battle_conf.agi_penalty_num.title", bundle: .module),
                            description: String(localized: "field.battle_conf.agi_penalty_num.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "vit_penalty_type",
                            sourceFile: "battle/battle.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.vit_penalty_type.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.vit_penalty_type.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.vit_penalty_type.option.2", bundle: .module)),
                            ]),
                            confDefault: .int(1),
                            title: String(localized: "field.battle_conf.vit_penalty_type.title", bundle: .module),
                            description: String(localized: "field.battle_conf.vit_penalty_type.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "vit_penalty_count",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: mobCountRange, unit: .none, quickValues: [2, 3, 5, 10]),
                            confDefault: .int(3),
                            dependencies: [vitPenaltyEnabled],
                            title: String(localized: "field.battle_conf.vit_penalty_count.title", bundle: .module),
                            description: String(localized: "field.battle_conf.vit_penalty_count.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "vit_penalty_num",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: positiveInt32Range, unit: .none, quickValues: [1, 5, 10, 20]),
                            confDefault: .int(5),
                            dependencies: [vitPenaltyEnabled],
                            title: String(localized: "field.battle_conf.vit_penalty_num.title", bundle: .module),
                            description: String(localized: "field.battle_conf.vit_penalty_num.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "battle.equipment_break",
                    title: String(localized: "section.battle.equipment_break.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "equip_natural_break_rate",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .percentage(base: 100), quickValues: [0, 1, 10, 100]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.equip_natural_break_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.equip_natural_break_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "equip_self_break_rate",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [0, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.equip_self_break_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.equip_self_break_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "equip_skill_break_rate",
                            sourceFile: "battle/battle.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [0, 50, 100, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.equip_skill_break_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.equip_skill_break_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "break_mob_equip",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.break_mob_equip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.break_mob_equip.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "battle.combat_rules",
                    title: String(localized: "section.battle.combat_rules.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "attribute_recover",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.attribute_recover.title", bundle: .module),
                            description: String(localized: "field.battle_conf.attribute_recover.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "delay_battle_damage",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.delay_battle_damage.title", bundle: .module),
                            description: String(localized: "field.battle_conf.delay_battle_damage.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "synchronize_damage",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.synchronize_damage.title", bundle: .module),
                            description: String(localized: "field.battle_conf.synchronize_damage.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "warg_can_falcon",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.warg_can_falcon.title", bundle: .module),
                            description: String(localized: "field.battle_conf.warg_can_falcon.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "autospell_check_range",
                            sourceFile: "battle/battle.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.autospell_check_range.title", bundle: .module),
                            description: String(localized: "field.battle_conf.autospell_check_range.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}

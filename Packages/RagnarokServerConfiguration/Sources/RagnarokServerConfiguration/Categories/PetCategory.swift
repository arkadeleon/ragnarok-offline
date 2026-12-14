//
//  PetCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationField {
    static let petAttackExpToMasterID = ID(target: .battleConf, key: "pet_attack_exp_to_master")
}

extension ConfigurationCategory {
    static let pet: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let hungryDelayRange = 10...Int(Int32.max)
        let petAttackExpEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.petAttackExpToMasterID,
            predicate: .equals(.bool(true))
        )

        return ConfigurationCategory(
            id: "pet",
            title: String(localized: "category.pet.title", bundle: .module),
            systemImage: "hare",
            sections: [
                Section(
                    id: "pet.catching_care",
                    title: String(localized: "section.pet.catching_care.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_catch_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.pet_catch_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_catch_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_legacy_formula",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_legacy_formula.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_legacy_formula.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_rename",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_rename.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_rename.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_friendly_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [100, 200, 500, 1000]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.pet_friendly_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_friendly_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_hungry_delay_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: hungryDelayRange, unit: .multiplier(base: 100), quickValues: [50, 100, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.pet_hungry_delay_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_hungry_delay_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_autofeed_always",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.pet_autofeed_always.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_autofeed_always.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_walk_speed",
                            sourceFile: "battle/pet.conf",
                            kind: .enumeration(options: [
                                .init(value: 1, title: String(localized: "field.battle_conf.pet_walk_speed.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.pet_walk_speed.option.2", bundle: .module)),
                                .init(value: 3, title: String(localized: "field.battle_conf.pet_walk_speed.option.3", bundle: .module)),
                            ]),
                            confDefault: .int(1),
                            title: String(localized: "field.battle_conf.pet_walk_speed.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_walk_speed.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "pet.equipment",
                    title: String(localized: "section.pet.equipment.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_equip_required",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.pet_equip_required.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_equip_required.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_unequip_destroy",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.pet_unequip_destroy.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_unequip_destroy.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "pet.combat_support",
                    title: String(localized: "section.pet.combat_support.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_attack_support",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_attack_support.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_attack_support.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_damage_support",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_damage_support.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_damage_support.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_status_support",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_status_support.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_status_support.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_support_min_friendly",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: 0...950, unit: .none, quickValues: [0, 500, 750, 900]),
                            confDefault: .int(900),
                            title: String(localized: "field.battle_conf.pet_support_min_friendly.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_support_min_friendly.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_support_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 200, 500]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.pet_support_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_support_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_attack_exp_to_master",
                            sourceFile: "battle/pet.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.pet_attack_exp_to_master.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_attack_exp_to_master.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_attack_exp_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            dependencies: [petAttackExpEnabled],
                            title: String(localized: "field.battle_conf.pet_attack_exp_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_attack_exp_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "pet_lv_rate",
                            sourceFile: "battle/pet.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .percentage(base: 1), quickValues: [0, 50, 100, 200]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.pet_lv_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.pet_lv_rate.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
